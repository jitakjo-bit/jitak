using System;
using System.Web.UI;

namespace WebApplication1.Admin
{
    public partial class AdminMaster : MasterPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            var role = (Session["Role"] ?? "").ToString();

            if (!role.Equals("Admin", StringComparison.OrdinalIgnoreCase))
            {
                Response.Redirect("~/Login.aspx");
                return;
            }

            litAdminName.Text = (Session["FullName"] ?? "Admin").ToString();
        }
    }
}
