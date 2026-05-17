using System;
using System.Linq;
using System.Web;
using System.Web.Mvc;
using Job.Models;

namespace Job.Controllers
{
    public class EmployerController : Controller
    {
        JobportalDataContext db = new JobportalDataContext();

        /* =====================================================
         *  HÀM CHECK NHÀ TUYỂN DỤNG ĐÃ LOGIN ĐÚNG ROLE CHƯA
         * =====================================================*/
        private bool EnsureEmployer()
        {
            if (Session["AccountId"] == null || Session["Role"] == null)
            {
                TempData["Error"] = "Bạn phải đăng nhập!";
                TempData["ReturnUrl"] = Request.RawUrl;
                return false;
            }

            if (Session["Role"].ToString() != "Employer")
            {
                TempData["Error"] = "Chỉ nhà tuyển dụng mới dùng trang này!";
                return false;
            }

            return true;
        }

        private Guid CurrentAccountId
        {
            get { return (Guid)Session["AccountId"]; }
        }

        /* =====================================================
         * 1. DASHBOARD
         * =====================================================*/
        public ActionResult Dashboard()
        {
            if (!EnsureEmployer())
                return RedirectToAction("Login", "Account");

            var stats = db.usp_Employer_DashboardStats(CurrentAccountId).FirstOrDefault();
            return View(stats);
        }

        /* =====================================================
         * 2. DANH SÁCH JOB CỦA TÔI
         * =====================================================*/
        public ActionResult MyJobs(short? status, int page = 1, int pageSize = 20)
        {
            if (!EnsureEmployer())
                return RedirectToAction("Login", "Account");

            var list = db.usp_Employer_GetMyJobs(CurrentAccountId, status, page, pageSize).ToList();
            ViewBag.Status = status;

            return View(list);
        }

        /* =====================================================
         * 3. TẠO JOB (GET)
         * =====================================================*/
        [HttpGet]
        public ActionResult CreateJob()
        {
            if (!EnsureEmployer())
                return RedirectToAction("Login", "Account");

            LoadDropdowns();
            return View();
        }

        /* =====================================================
         * 3. TẠO JOB (POST)
         * =====================================================*/
        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult CreateJob(JobCreateEditView model)
        {
            if (!EnsureEmployer())
                return RedirectToAction("Login", "Account");

            if (!ModelState.IsValid)
            {
                LoadDropdowns();
                return View(model);
            }

            Guid? jobId = null;

            db.usp_Employer_CreateJob(
                CurrentAccountId,
                model.Title,
                model.Description,
                model.Requirements,
                model.SalaryId,
                model.IndustryId,
                model.LocationId,
                model.ExperienceId,
                model.EmploymentType,
                model.ExpiresAt,
                ref jobId
            );

            TempData["Success"] = "Tạo tin tuyển dụng thành công!";
            return RedirectToAction("MyJobs");
        }

        /* =====================================================
         * 4. SỬA JOB (GET)
         * =====================================================*/
        [HttpGet]
        public ActionResult EditJob(Guid id)
        {
            if (!EnsureEmployer())
                return RedirectToAction("Login", "Account");

            var job = db.Jobs.FirstOrDefault(j =>
                   j.job_id == id &&
                   j.created_by == CurrentAccountId &&
                   j.is_deleted == false
            );

            if (job == null)
                return HttpNotFound();

            var model = new JobCreateEditView
            {
                JobId = job.job_id,
                Title = job.title,
                Description = job.description,
                Requirements = job.requirements,
                SalaryId = job.salary_id,
                IndustryId = job.industry_id,
                LocationId = job.location_id,
                ExperienceId = job.experience_id,
                EmploymentType = job.employment_type,
                ExpiresAt = job.expires_at
            };

            LoadDropdowns();
            ViewBag.Status = job.status;

            return View(model);
        }

        /* =====================================================
         * 4. SỬA JOB (POST)
         * =====================================================*/
        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult EditJob(JobCreateEditView model)
        {
            if (!EnsureEmployer())
                return RedirectToAction("Login", "Account");

            if (model.JobId == null || !ModelState.IsValid)
            {
                LoadDropdowns();
                return View(model);
            }

            db.usp_Employer_UpdateJob(
                CurrentAccountId,
                model.JobId.Value,
                model.Title,
                model.Description,
                model.Requirements,
                model.SalaryId,
                model.IndustryId,
                model.LocationId,
                model.ExperienceId,
                model.EmploymentType,
                model.ExpiresAt
            );

            TempData["Success"] = "Cập nhật tin tuyển dụng thành công!";
            return RedirectToAction("MyJobs", new { id = model.JobId });
        }

        /* =====================================================
         * 5. GỬI JOB → CHỜ DUYỆT
         * =====================================================*/
        [HttpPost]
        public ActionResult SubmitJob(Guid id)
        {
            if (!EnsureEmployer())
                return RedirectToAction("Login", "Account");

            db.usp_Employer_SubmitJobForApproval(CurrentAccountId, id);

            TempData["Success"] = "Tin tuyển dụng đã gửi đến Admin để duyệt.";
            return RedirectToAction("MyJobs");
        }

        /* =====================================================
         * 6. XÓA JOB
         * =====================================================*/
        [HttpPost]
        public ActionResult DeleteJob(Guid id)
        {
            if (!EnsureEmployer())
                return RedirectToAction("Login", "Account");

            db.usp_Employer_DeleteJob(CurrentAccountId, id);

            TempData["Success"] = "Xóa tin tuyển dụng thành công!";
            return RedirectToAction("MyJobs");
        }

        /* =====================================================
         * 7. DANH SÁCH ỨNG VIÊN CHO JOB
         * =====================================================*/
        public ActionResult Applications(Guid id, byte? status, int page = 1, int pageSize = 20)
        {
            if (!EnsureEmployer())
                return RedirectToAction("Login", "Account");

            var apps = db.usp_Employer_GetApplicationsByJob(
                CurrentAccountId,
                id,
                status,
                page,
                pageSize
            ).ToList();

            ViewBag.JobId = id;
            ViewBag.Status = status;

            return View(apps);
        }

        /* =====================================================
         * 8. CẬP NHẬT TRẠNG THÁI ỨNG TUYỂN
         * =====================================================*/
        [HttpPost]
        public ActionResult UpdateApplicationStatus(Guid applicationId, byte newStatus, string note, Guid jobId)
        {
            if (!EnsureEmployer())
                return RedirectToAction("Login", "Account");

            db.usp_Employer_UpdateApplicationStatus(
                CurrentAccountId,
                applicationId,
                newStatus,
                note
            );

            TempData["Success"] = "Cập nhật trạng thái hồ sơ thành công!";
            return RedirectToAction("Applications", new { id = jobId });
        }

        /* =====================================================
         * 9. HỒ SƠ CÔNG TY (GET)
         * =====================================================*/
        [HttpGet]
        public ActionResult CompanyProfile()
        {
            if (!EnsureEmployer())
                return RedirectToAction("Login", "Account");

            var c = db.Companies.FirstOrDefault(x =>
                    x.account_id == CurrentAccountId &&
                    x.is_deleted == false);

            if (c == null)
                return HttpNotFound();

            var model = new EmployerCompanyProfileView
            {
                CompanyName = c.company_name,
                TaxCode = c.tax_code,
                Website = c.website,
                Phone = c.phone,
                Address = c.address,
                LogoUrl = c.logo_url,
                IsVerified = c.is_verified
            };

            return View(model);
        }

        /* =====================================================
         * 9. HỒ SƠ CÔNG TY (POST)
         * =====================================================*/
        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult CompanyProfile(EmployerCompanyProfileView model, HttpPostedFileBase logoFile)
        {
            if (!EnsureEmployer())
                return RedirectToAction("Login", "Account");

            if (!ModelState.IsValid)
                return View(model);

            if (logoFile != null)
            {
                string fileName = Guid.NewGuid() + System.IO.Path.GetExtension(logoFile.FileName);
                string path = "/Uploads/Logos/" + fileName;
                logoFile.SaveAs(Server.MapPath(path));
                model.LogoUrl = path;
            }

            db.usp_Employer_UpdateCompany(
                CurrentAccountId,
                model.CompanyName,
                model.TaxCode,
                model.Website,
                model.Phone,
                model.Address,
                model.LogoUrl
            );

            TempData["Success"] = "Cập nhật hồ sơ công ty thành công!";
            return RedirectToAction("CompanyProfile");
        }

        /* =====================================================
         * 10. LOAD DROPDOWN
         * =====================================================*/
        private void LoadDropdowns()
        {
            ViewBag.SalaryList = new SelectList(db.SalaryRanges.Where(x => !x.is_deleted), "salary_id", "label");
            ViewBag.IndustryList = new SelectList(db.Industries.Where(x => !x.is_deleted), "industry_id", "name");
            ViewBag.LocationList = new SelectList(db.Locations.Where(x => !x.is_deleted), "location_id", "province");
            ViewBag.ExperienceList = new SelectList(db.ExperienceLevels.Where(x => !x.is_deleted), "exp_id", "label");
        }
        public ActionResult CV(Guid id)
        {
            if (Session["AccountId"] == null || Session["Role"].ToString() != "Employer")
                return RedirectToAction("Login", "Account");

            var app = db.Applications.FirstOrDefault(a => a.application_id == id && a.is_deleted == false);

            if (app == null)
                return HttpNotFound();

            var candidate = db.CandidateProfiles
                              .FirstOrDefault(c => c.account_id == app.candidate_id && c.is_deleted == false);

            if (candidate == null)
                return HttpNotFound();

            var viewModel = new CandidateApplicationDetailView
            {
                ApplicationId = app.application_id,
                FullName = candidate.full_name,
                Phone = candidate.phone,
                Headline = candidate.headline,
                Summary = candidate.summary,
                AvatarUrl = candidate.avatar_url,

                CVUrl = app.cv_url,   // <<<<<< SỬA Ở ĐÂY
                AppliedAt = app.applied_at,
                Status = app.status,
                RecruiterNote = app.recruiter_note
            };

            return View(viewModel);
        }




    }
}
