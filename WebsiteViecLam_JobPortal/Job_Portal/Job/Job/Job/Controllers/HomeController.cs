using System;
using System.Collections.Generic;
using System.Linq;
using System.Web.Mvc;
using Job.Models;
using System.Web;
using System.IO;


namespace Job.Controllers
{
    public class HomeController : Controller
    {
        JobportalDataContext db = new JobportalDataContext();

        // ===========================
        // 1. TRANG CHỦ (INDEX)
        // ===========================
        public ActionResult Index(int page = 1, int pageSize = 9)
        {
            ViewBag.Locations = db.Locations
                .Select(x => x.province)
                .Distinct()
                .ToList();

            var jobs = (
                from j in db.Jobs
                join c in db.Companies on j.company_id equals c.company_id
                join s in db.SalaryRanges on j.salary_id equals s.salary_id into sal
                from s in sal.DefaultIfEmpty()
                join l in db.Locations on j.location_id equals l.location_id into loc
                from l in loc.DefaultIfEmpty()
                where j.status == 2 && j.is_deleted == false
                orderby j.posted_at descending
                select new JobListView
                {
                    JobId = j.job_id,
                    Title = j.title,
                    CompanyName = c.company_name,
                    LogoUrl = c.logo_url,
                    Salary = s.label,
                    Location = l.province,
                    PostedAt = j.posted_at
                }
            ).ToList();

            int totalJobs = jobs.Count();
            int skip = (page - 1) * pageSize;

            ViewBag.Page = page;
            ViewBag.TotalPages = (int)Math.Ceiling((double)totalJobs / pageSize);

            return View(jobs.Skip(skip).Take(pageSize).ToList());
        }


        // ===========================
        // 2. LỌC JOB THEO KHU VỰC
        // ===========================
        public ActionResult FilterJobs(string type)
        {
            var jobs = from j in db.Jobs
                       join c in db.Companies on j.company_id equals c.company_id
                       join s in db.SalaryRanges on j.salary_id equals s.salary_id into sal
                       from s in sal.DefaultIfEmpty()
                       join l in db.Locations on j.location_id equals l.location_id into loc
                       from l in loc.DefaultIfEmpty()
                       where j.status == 2 && j.is_deleted == false
                       select new JobListView
                       {
                           JobId = j.job_id,
                           Title = j.title,
                           CompanyName = c.company_name,
                           LogoUrl = c.logo_url,
                           Salary = s.label,
                           Location = l.province
                       };

            switch (type)
            {
                case "hanoi":
                    jobs = jobs.Where(x => x.Location.Contains("Hà Nội"));
                    break;

                case "hcm":
                    jobs = jobs.Where(x => x.Location.Contains("Hồ Chí Minh"));
                    break;

                case "mienbac":
                    jobs = jobs.Where(x =>
                        x.Location.Contains("Hà Nội") ||
                        x.Location.Contains("Hải Phòng") ||
                        x.Location.Contains("Nam Định") ||
                        x.Location.Contains("Ninh Bình"));
                    break;

                case "miennam":
                    jobs = jobs.Where(x =>
                        x.Location.Contains("Hồ Chí Minh") ||
                        x.Location.Contains("Cần Thơ") ||
                        x.Location.Contains("Đồng Nai"));
                    break;
            }

            return PartialView("_JobItems", jobs.ToList());
        }


        // ===========================
        // 3. TÌM KIẾM JOB
        // ===========================
        public ActionResult Search(string keyword, string location, int page = 1, int pageSize = 9)
        {
            ViewBag.Keyword = keyword;
            ViewBag.Location = location;

            ViewBag.Locations = db.Locations
                .Select(x => x.province)
                .Distinct()
                .ToList();

            var query = from j in db.Jobs
                        join c in db.Companies on j.company_id equals c.company_id
                        join s in db.SalaryRanges on j.salary_id equals s.salary_id into sal
                        from s in sal.DefaultIfEmpty()
                        join l in db.Locations on j.location_id equals l.location_id into loc
                        from l in loc.DefaultIfEmpty()
                        where j.status == 2 && j.is_deleted == false
                        select new JobListView
                        {
                            JobId = j.job_id,
                            Title = j.title,
                            CompanyName = c.company_name,
                            LogoUrl = c.logo_url,
                            Salary = s.label,
                            Location = l.province,
                            PostedAt = j.posted_at
                        };

            if (!string.IsNullOrEmpty(keyword))
                query = query.Where(x => x.Title.Contains(keyword) || x.CompanyName.Contains(keyword));

            if (!string.IsNullOrEmpty(location))
                query = query.Where(x => x.Location.Contains(location));

            var result = query.ToList();

            int total = result.Count();
            int skip = (page - 1) * pageSize;

            ViewBag.Page = page;
            ViewBag.TotalPages = (int)Math.Ceiling((double)total / pageSize);

            return View("Search", result.Skip(skip).Take(pageSize).ToList());
        }

        //Chi tiết
        public ActionResult JobDetail(Guid id)
        {
            var result = db.usp_Candidate_GetJobDetail(id).FirstOrDefault();

            if (result == null)
                return HttpNotFound();

            JobDetailView vm = new JobDetailView
            {
                JobId = result.job_id,
                Title = result.title,
                Description = result.description,
                Requirements = result.requirements,
                SalaryLabel = result.salary_label,
                IndustryName = result.industry_name,
                ExperienceLabel = result.experience_label,
                LocationName = result.province,
                EmploymentType = result.employment_type,
                ViewCount = result.view_count,

                CompanyName = result.company_name,
                CompanyLogo = result.logo_url,
                CompanyWebsite = result.website,
                CompanyAddress = result.address
            };

            return View(vm);
        }


        public ActionResult UploadCV(Guid jobId)
        {
            // Kiểm tra đăng nhập
            if (Session["AccountId"] == null)
            {
                TempData["ReturnUrl"] = "/Home/UploadCV?jobId=" + jobId;
                return RedirectToAction("Login", "Account");
            }

            // Kiểm tra đúng vai trò
            if ((int)Session["RoleId"] != 3)
                return Content("❌ Chỉ ứng viên mới được ứng tuyển.");

            ViewBag.JobId = jobId;
            return View();
        }
        [HttpPost]
        public ActionResult UploadCV(Guid jobId, HttpPostedFileBase cvFile, string coverLetter)
        {
            if (cvFile == null)
            {
                ViewBag.Error = "Hãy chọn file CV!";
                ViewBag.JobId = jobId;
                return View();
            }

            string fileName = Guid.NewGuid() + "_" + cvFile.FileName;
            string url = "/Uploads/CV/" + fileName;
            cvFile.SaveAs(Server.MapPath(url));

            var accountId = (Guid)Session["AccountId"];

            // GỌI STORED PROCEDURE ĐỦ 4 THAM SỐ
            db.usp_Candidate_ApplyJob(accountId, jobId, url, coverLetter);

            TempData["Success"] = "Ứng tuyển thành công!";
            return RedirectToAction("JobDetail", new { id = jobId });
        }


        public ActionResult ApplyJob(Guid id)
        {
            if (Session["AccountId"] == null)
            {
                TempData["ReturnUrl"] = "/Home/UploadCV?jobId=" + id;
                return RedirectToAction("Login", "Account");
            }

            return RedirectToAction("UploadCV", new { jobId = id });
        }
        private bool EnsureCandidate()
        {
            if (Session["AccountId"] == null || Session["Role"].ToString() != "Candidate")
                return false;

            return true;
        }

        private Guid CurrentAccountId
            => (Guid)Session["AccountId"];
        public ActionResult Profile()
        {
            if (!EnsureCandidate())
                return RedirectToAction("Login", "Account");

            var profile = db.CandidateProfiles
                .FirstOrDefault(x => 
                      x.account_id == CurrentAccountId 
                      && x.is_deleted == false
                      && x.is_default_cv == true);

            return View(profile);
        }

    }
}
