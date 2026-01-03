using System;
using System.Web;
using System.Web.UI;

namespace WebApplication1.Provider
{
    public partial class ProviderMaster : MasterPage
    {
        protected void Page_Init(object sender, EventArgs e)
        {
            try
            {
                if (ScriptManager.ScriptResourceMapping.GetDefinition("jquery") == null)
                {
                    ScriptManager.ScriptResourceMapping.AddDefinition("jquery",
                        new ScriptResourceDefinition
                        {
                            CdnPath = "https://code.jquery.com/jquery-3.7.1.min.js",
                            CdnDebugPath = "https://code.jquery.com/jquery-3.7.1.js",
                            CdnSupportsSecureConnection = true
                        });
                }
            }
            catch { }
        }

        protected void Page_Load(object sender, EventArgs e)
        {

            var role = (Session["Role"] ?? "").ToString();

            if (!role.Equals("Provider", StringComparison.OrdinalIgnoreCase))
            {
                Response.Redirect("~/Login.aspx");
                return;
            }

            litProviderName.Text = (Session["FullName"] ?? "Provider").ToString();

            MarkActiveNav();
        }

        private void MarkActiveNav()
        {
            var path = (Request.AppRelativeCurrentExecutionFilePath ?? "").ToLowerInvariant();


            lnkProvDashboard.Attributes["class"] = "";
            lnkProvProfile.Attributes["class"] = "";
            lnkProvMyServices.Attributes["class"] = "";
            lnkProvRequests.Attributes["class"] = "";
            lnkProvSettings.Attributes["class"] = "";

            if (path.Contains("/provider/dashboard.aspx"))
                lnkProvDashboard.Attributes["class"] = "active";
            else if (path.Contains("/provider/profile.aspx"))
                lnkProvProfile.Attributes["class"] = "active";
            else if (path.Contains("/provider/myservices.aspx"))
                lnkProvMyServices.Attributes["class"] = "active";
            else if (path.Contains("/provider/requests.aspx"))
                lnkProvRequests.Attributes["class"] = "active";
            else if (path.Contains("/provider/settings.aspx"))
                lnkProvSettings.Attributes["class"] = "active";
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            Session.Clear();
            Session.Abandon();


            if (Request.Cookies["ASP.NET_SessionId"] != null)
            {
                var c = new HttpCookie("ASP.NET_SessionId", "");
                c.Expires = DateTime.Now.AddDays(-1);
                Response.Cookies.Add(c);
            }

            Response.Redirect("~/Login.aspx");
        }
    }
}
