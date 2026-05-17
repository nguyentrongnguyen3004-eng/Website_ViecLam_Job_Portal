using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace Job.Models
{
    public class AdminCompanyView
    {
        public Guid company_id { get; set; }
        public string company_name { get; set; }
        public string tax_code { get; set; }
        public string website { get; set; }
        public string phone { get; set; }
        public bool is_verified { get; set; }       // BIT -> bool
        public DateTime created_at { get; set; }
        public string username { get; set; }
        public string email { get; set; }
    }
}