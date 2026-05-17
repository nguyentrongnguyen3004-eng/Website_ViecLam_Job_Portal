using System;
using System.Linq;
using System.Web.Mvc;
using Job.Models;
using BCrypt.Net;

namespace Job.Controllers
{
    public class AccountController : Controller
    {
        JobportalDataContext data = new JobportalDataContext();

        // ------------------ ĐĂNG KÝ ------------------
        [HttpGet]
        public ActionResult Dangky()
        {
            return View();
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Dangky(string username, string email, string matkhau, string vaitro, string fullname, string companyname)
        {
            try
            {
                // Kiểm tra trùng username/email
                var exists = data.Accounts.FirstOrDefault(a => a.email == email || a.username == username);
                if (exists != null)
                {
                    ViewBag.Error = "Username hoặc Email đã tồn tại!";
                    return View();
                }

                // Mã hoá mật khẩu bằng BCrypt
                string hash = BCrypt.Net.BCrypt.HashPassword(matkhau);

                // Mặc định role_name
                string roleName = vaitro == "Employer" ? "Employer" : "Candidate";

                // Gọi stored procedure trong DB
                data.usp_RegisterAccount(
                    username,
                    email,
                    hash,
                    roleName,
                    fullname,
                    companyname
                );

                TempData["Success"] = "Đăng ký thành công!";
                return RedirectToAction("Login");
            }
            catch (Exception ex)
            {
                ViewBag.Error = ex.Message;
                return View();
            }
        }




        // ------------------ ĐĂNG NHẬP ------------------
        [HttpGet]
        public ActionResult Login()
        {
            return View();
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Login(string username_or_email, string matkhau)
        {
            try
            {
                if (string.IsNullOrEmpty(username_or_email) || string.IsNullOrEmpty(matkhau))
                {
                    ViewBag.Error = "Vui lòng nhập đầy đủ thông tin!";
                    return View();
                }

                var acc = data.usp_Login(username_or_email).FirstOrDefault();


                if (acc == null)
                {
                    ViewBag.Error = "Sai tài khoản hoặc mật khẩu!";
                    return View();
                }

                if (!BCrypt.Net.BCrypt.Verify(matkhau, acc.stored_password_hash))
                {
                    ViewBag.Error = "Sai mật khẩu!";
                    return View();
                }

                // LƯU SESSION ĐÚNG
                Session["AccountId"] = acc.account_id;
                Session["UserName"] = acc.username;
                Session["Email"] = acc.email;
                Session["Role"] = acc.role_name;

                if (acc.role_name == "Candidate")
                    Session["RoleId"] = 3;
                else if (acc.role_name == "Employer")
                    Session["RoleId"] = 2;
                else
                    Session["RoleId"] = 1;

                // Nếu có ReturnUrl → quay lại UploadCV
                if (TempData["ReturnUrl"] != null)
                    return Redirect(TempData["ReturnUrl"].ToString());

                return RedirectToAction("Index", "Home");
            }
            catch (Exception ex)
            {
                ViewBag.Error = ex.Message;
                return View();
            }
        }




        // ------------------ ĐĂNG XUẤT ------------------
        public ActionResult Logout()
        {
            Session.Clear();
            Session.Abandon();

            return RedirectToAction("Index", "Home");
        }


    }
}
