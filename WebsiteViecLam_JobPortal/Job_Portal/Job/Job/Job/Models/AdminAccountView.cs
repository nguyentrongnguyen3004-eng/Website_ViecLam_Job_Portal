using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace Job.Models
{
    public class AdminAccountView
    {
        public Guid account_id { get; set; }
        public string username { get; set; }
        public string email { get; set; }
        public string role_name { get; set; }
        public bool is_active { get; set; }     // bool
        public bool is_locked { get; set; }     // bool
        public DateTime created_at { get; set; }
        public DateTime? last_login_at { get; set; }
        public string full_name { get; set; }
        public string company_name { get; set; }
    }
}