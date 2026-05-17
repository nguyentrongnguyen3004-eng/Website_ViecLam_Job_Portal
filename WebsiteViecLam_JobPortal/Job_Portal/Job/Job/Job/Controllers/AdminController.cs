using System;
using System.Linq;
using System.Web.Mvc;
using Job.Models;
using System.Collections.Generic;

namespace Job.Controllers
{
    public class AdminController : Controller
    {
        private JobportalDataContext db = new JobportalDataContext();

        private bool IsAdmin()
        {
            return Session["Role"] != null && Session["Role"].ToString() == "Admin";
            // hoặc nếu bạn đang lưu role_id:
            // return Session["role"] != null && (int)Session["role"] == 1;
        }

        private ActionResult NeedLogin()
        {
            return RedirectToAction("Login", "Account");
        }
        // =====================
        //       DASHBOARD
        // =====================
        public ActionResult Dashboard()
        {
            if (!IsAdmin()) return NeedLogin();

            // proc trả về 1 resultset duy nhất: 6 số thống kê
            var stat = db.usp_Admin_Statistics().FirstOrDefault();

            var model = new AdminDashboardView
            {
                TotalEmployers = stat?.TotalEmployers ?? 0,
                TotalCandidates = stat?.TotalCandidates ?? 0,
                TotalJobs = stat?.TotalJobs ?? 0,
                TotalActiveJobs = stat?.TotalActiveJobs ?? 0,
                TotalApplications = stat?.TotalApplications ?? 0,
                TotalVerifiedCompanies = stat?.TotalVerifiedCompanies ?? 0
            };

            return View(model);
        }

        // ====================
        //   QUẢN LÝ ACCOUNT
        // ====================
        // =====================
        //    QUẢN LÝ ACCOUNT
        // =====================
        public ActionResult Accounts()
        {
            if (!IsAdmin()) return NeedLogin();

            var result = db.usp_Admin_GetAccounts(
                    null,   // role_id
                    null,   // is_locked
                    null,   // is_active
                    null,   // search
                    1,      // page
                    100     // pageSize
                )
                .Select(a => new AdminAccountView
                {
                    account_id = a.account_id,
                    username = a.username,
                    email = a.email,
                    role_name = a.role_name,
                    is_active = a.is_active,       // BIT NOT NULL -> bool
                    is_locked = a.is_locked,       // BIT NOT NULL -> bool
                    created_at = a.created_at,      // NOT NULL -> DateTime
                    last_login_at = a.last_login_at,   // có thể null -> DateTime?
                    full_name = a.candidate_name,
                    company_name = a.company_name
                })
                .ToList();

            return View(result);
        }


        public ActionResult Lock(Guid id)
        {
            if (!IsAdmin()) return NeedLogin();

            db.usp_Admin_LockUnlockAccount((Guid)Session["AccountId"], id, true, "Admin khóa tài khoản");

            return RedirectToAction("Accounts");
        }

        public ActionResult Unlock(Guid id)
        {
            if (!IsAdmin()) return NeedLogin();

            db.usp_Admin_LockUnlockAccount((Guid)Session["AccountId"], id, false, "Admin mở khóa tài khoản");


            return RedirectToAction("Accounts");
        }

        // ====================
        //   QUẢN LÝ CÔNG TY
        // ====================
        // =====================
        //    QUẢN LÝ COMPANY
        // =====================
        public ActionResult Companies()
        {
            if (!IsAdmin()) return NeedLogin();

            var list = db.usp_Admin_GetCompanies(null, 1, 50)
                .Select(c => new AdminCompanyView
                {
                    company_id = c.company_id,
                    company_name = c.company_name,
                    tax_code = c.tax_code,
                    website = c.website,
                    phone = c.phone,
                    // address   = c.address,  // <- PROC không trả address, bỏ dòng này
                    username = c.username,
                    email = c.email,
                    is_verified = c.is_verified,
                    created_at = c.created_at
                })
                .ToList();

            return View(list);
        }


        public ActionResult Verify(Guid id)
        {
            if (!IsAdmin()) return NeedLogin();

            db.usp_Admin_VerifyCompany((Guid)Session["AccountId"], id, true);
            return RedirectToAction("Companies");
        }

        public ActionResult Unverify(Guid id)
        {
            if (!IsAdmin()) return NeedLogin();

            db.usp_Admin_VerifyCompany((Guid)Session["AccountId"], id, false);
            return RedirectToAction("Companies");
        }


        // ====================
        //   QUẢN LÝ JOBS
        // ====================
        // =====================
        //      QUẢN LÝ JOB
        // =====================
        public ActionResult Jobs()
        {
            if (!IsAdmin()) return NeedLogin();

            var jobs = db.usp_Admin_GetJobs(null, 1, 100)
                .Select(j => new AdminJobView
                {
                    job_id = j.job_id,
                    title = j.title,
                    company_name = j.company_name,
                    posted_by = j.posted_by,
                    status = j.status,               // short
                    created_at = j.created_at,       // DateTime
                    posted_at = j.posted_at,         // DateTime?
                    view_count = j.view_count        // int
        })
                .ToList();

            return View(jobs);
        }



        public ActionResult Approve(Guid id)
        {
            if (!IsAdmin()) return NeedLogin();

            db.usp_Admin_ApproveJob((Guid)Session["AccountId"], id);
            return RedirectToAction("Jobs");
        }


        public ActionResult Reject(Guid id)
        {
            if (!IsAdmin()) return NeedLogin();
            return View(id);
        }

        [HttpPost]
        public ActionResult Reject(Guid id, string reason)
        {
            if (!IsAdmin()) return NeedLogin();

            db.usp_Admin_RejectJob((Guid)Session["AccountId"], id, reason);
            return RedirectToAction("Jobs");
        }


        public ActionResult Hide(Guid id)
        {
            if (!IsAdmin()) return NeedLogin();

            db.usp_Admin_HideShowJob((Guid)Session["AccountId"], id, true);
            return RedirectToAction("Jobs");
        }


        public ActionResult Show(Guid id)
        {
            if (!IsAdmin()) return NeedLogin();

            db.usp_Admin_HideShowJob((Guid)Session["AccountId"], id, false);
            return RedirectToAction("Jobs");
        }

    }
}
