using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace Job.Models
{
    public class AdminJobView
    {
        public Guid job_id { get; set; }
        public string title { get; set; }
        public string company_name { get; set; }
        public string posted_by { get; set; }
        public short status { get; set; }              // SMALLINT -> short
        public DateTime created_at { get; set; }       // NOT NULL -> DateTime
        public DateTime? posted_at { get; set; }       // NULLABLE -> DateTime?
        public int view_count { get; set; }
    }
}