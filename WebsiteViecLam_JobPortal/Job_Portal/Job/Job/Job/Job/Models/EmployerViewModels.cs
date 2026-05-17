using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System;
using System.ComponentModel.DataAnnotations;


namespace Job.Models
{
    public class JobCreateEditView
    {
        public Guid? JobId { get; set; }   // null khi tạo mới

        [Required(ErrorMessage = "Tiêu đề không được để trống")]
        public string Title { get; set; }

        [Required(ErrorMessage = "Mô tả công việc không được để trống")]
        public string Description { get; set; }

        public string Requirements { get; set; }

        [Display(Name = "Mức lương")]
        public int? SalaryId { get; set; }

        [Display(Name = "Ngành nghề")]
        public int? IndustryId { get; set; }

        [Display(Name = "Địa điểm")]
        public int? LocationId { get; set; }

        [Display(Name = "Kinh nghiệm")]
        public int? ExperienceId { get; set; }

        [Display(Name = "Hình thức làm việc")]
        public string EmploymentType { get; set; }

        [Display(Name = "Ngày hết hạn")]
        public DateTime? ExpiresAt { get; set; }
    }

    public class EmployerCompanyProfileView
    {
        [Required]
        [Display(Name = "Tên công ty")]
        public string CompanyName { get; set; }

        [Display(Name = "Mã số thuế")]
        public string TaxCode { get; set; }

        [Display(Name = "Website")]
        public string Website { get; set; }

        [Display(Name = "Số điện thoại")]
        public string Phone { get; set; }

        [Display(Name = "Địa chỉ")]
        public string Address { get; set; }

        public string LogoUrl { get; set; }

        public bool IsVerified { get; set; }
    }
}