using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace Job.Models
{
    public class JobListView
    {
        public System.Guid JobId { get; set; }
        public string Title { get; set; }
        public string CompanyName { get; set; }
        public string LogoUrl { get; set; }
        public string Salary { get; set; }
        public string Location { get; set; }
        public System.DateTime? PostedAt { get; set; }
    }
}