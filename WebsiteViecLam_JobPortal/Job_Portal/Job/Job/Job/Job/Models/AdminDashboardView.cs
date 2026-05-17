using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using Job.Models;

namespace Job.Models
{
    public class AdminDashboardView
    {
        public int TotalEmployers { get; set; }
        public int TotalCandidates { get; set; }
        public int TotalJobs { get; set; }
        public int TotalActiveJobs { get; set; }
        public int TotalApplications { get; set; }
        public int TotalVerifiedCompanies { get; set; }
    }
}
