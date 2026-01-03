using System;
using System.Web.UI;

namespace WebApplication1.Customer
{
    public partial class CustomerMaster : MasterPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {

            var role = (Session["Role"] ?? "").ToString();
            if (!role.Equals("Customer", StringComparison.OrdinalIgnoreCase))
            {
                Response.Redirect("~/Login.aspx");
                return;
            }

            litFullName.Text = (Session["FullName"] ?? "Customer").ToString();
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            Session.Clear();
            Session.Abandon();
            Response.Redirect("~/Default.aspx");
        }
    }
}
