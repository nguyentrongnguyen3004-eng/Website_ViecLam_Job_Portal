using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace Job.Models
{
    public class CandidateApplicationDetailView
    {
        public Guid ApplicationId { get; set; }

        // CandidateProfile
        public string FullName { get; set; }
        public string Phone { get; set; }
        public string Headline { get; set; }
        public string Summary { get; set; }
        public string AvatarUrl { get; set; }
        public string CVUrl { get; set; }

        // Application
        public DateTime AppliedAt { get; set; }
        public byte Status { get; set; }
        public string RecruiterNote { get; set; }
    }
}