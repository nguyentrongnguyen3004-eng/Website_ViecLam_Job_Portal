using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace Job.Models
{
    public class JobDetailView
    {
        public Guid JobId { get; set; }
        public string Title { get; set; }
        public string Description { get; set; }
        public string Requirements { get; set; }

        public string SalaryLabel { get; set; }
        public string IndustryName { get; set; }
        public string ExperienceLabel { get; set; }
        public string LocationName { get; set; }
        public string EmploymentType { get; set; }

        public int ViewCount { get; set; }

        public string CompanyName { get; set; }
        public string CompanyLogo { get; set; }
        public string CompanyWebsite { get; set; }
        public string CompanyAddress { get; set; }
    }
}