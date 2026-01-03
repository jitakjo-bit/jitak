using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.IO;

namespace WebApplication1.Provider
{
    public partial class Profile : System.Web.UI.Page
    {
        private string Cs => ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
                LoadProfile();
        }

        private Guid GetUserIdOrRedirect()
        {
            var obj = Session["UserId"];
            if (obj is Guid g) return g;

            Guid id;
            if (Guid.TryParse(obj?.ToString(), out id)) return id;

            Response.Redirect("~/Login.aspx");
            return Guid.Empty;
        }

        private void LoadProfile()
        {
            var userId = GetUserIdOrRedirect();
            if (userId == Guid.Empty) return;

            using (var con = new SqlConnection(Cs))
            using (var cmd = new SqlCommand(@"
SELECT
  u.FullName, u.Email, u.Phone,
  p.DisplayName, p.City, p.Bio, p.LogoPath, p.Status
FROM dbo.Users u
LEFT JOIN dbo.ProviderProfiles p ON p.ProviderUserId = u.UserId
WHERE u.UserId = @id;", con))
            {
                cmd.Parameters.AddWithValue("@id", userId);
                con.Open();

                using (var r = cmd.ExecuteReader())
                {
                    if (!r.Read())
                    {
                        ShowAlert("danger", "User not found.");
                        return;
                    }

                    txtDisplayName.Text = (r["DisplayName"] == DBNull.Value ? "" : r["DisplayName"].ToString());
                    txtCity.Text = (r["City"] == DBNull.Value ? "" : r["City"].ToString());
                    txtBio.Text = (r["Bio"] == DBNull.Value ? "" : r["Bio"].ToString());

                    var logo = (r["LogoPath"] == DBNull.Value ? "" : r["LogoPath"].ToString());
                    imgLogo.ImageUrl = string.IsNullOrWhiteSpace(logo) ? "~/assets/img/placeholder.png" : logo;

                    var status = (r["Status"] == DBNull.Value ? "Pending" : r["Status"].ToString());
                    litStatusBadge.Text = RenderStatus(status);
                }
            }
        }

        protected void btnReload_Click(object sender, EventArgs e)
        {
            litAlert.Text = "";
            LoadProfile();
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            var userId = GetUserIdOrRedirect();
            if (userId == Guid.Empty) return;

            var display = (txtDisplayName.Text ?? "").Trim();
            if (display.Length < 2)
            {
                ShowAlert("danger", "Display name is required.");
                return;
            }

            var city = (txtCity.Text ?? "").Trim();
            var bio = (txtBio.Text ?? "").Trim();

            string logoPath = null;
            if (fuLogo.HasFile)
            {
                var ext = Path.GetExtension(fuLogo.FileName).ToLowerInvariant();
                if (ext != ".jpg" && ext != ".jpeg" && ext != ".png")
                {
                    ShowAlert("danger", "Logo must be jpg/png.");
                    return;
                }

                var folder = Server.MapPath("~/uploads/providers/");
                Directory.CreateDirectory(folder);

                var fileName = $"{userId:N}_{DateTime.Now:yyyyMMddHHmmss}{ext}";
                var fullPath = Path.Combine(folder, fileName);
                fuLogo.SaveAs(fullPath);

                logoPath = $"~/uploads/providers/{fileName}";
            }

            using (var con = new SqlConnection(Cs))
            using (var cmd = new SqlCommand(@"
IF EXISTS (SELECT 1 FROM dbo.ProviderProfiles WHERE ProviderId = @id)
BEGIN
    UPDATE dbo.ProviderProfiles
    SET DisplayName = @dn,
        City        = @city,
        Bio         = @bio,
        LogoPath    = COALESCE(@logo, LogoPath),
        Status      = CASE WHEN Status='Approved' THEN 'Approved' ELSE 'Pending' END,
        RequestedAt = CASE WHEN Status='Approved' THEN RequestedAt ELSE SYSDATETIME() END
    WHERE ProviderId = @id;
END
ELSE
BEGIN
    INSERT INTO dbo.ProviderProfiles
        (ProviderId, DisplayName, City, Bio, LogoPath, Status, RequestedAt)
    VALUES
        (@id, @dn, @city, @bio, @logo, 'Pending', SYSDATETIME());
END
", con))
            {
                cmd.Parameters.Add("@id", SqlDbType.UniqueIdentifier).Value = userId;
                cmd.Parameters.Add("@dn", SqlDbType.NVarChar, 160).Value = display;

                cmd.Parameters.Add("@city", SqlDbType.NVarChar, 100).Value =
                    string.IsNullOrWhiteSpace(city) ? (object)DBNull.Value : city;

                cmd.Parameters.Add("@bio", SqlDbType.NVarChar, 600).Value =
                    string.IsNullOrWhiteSpace(bio) ? (object)DBNull.Value : bio;

                cmd.Parameters.Add("@logo", SqlDbType.NVarChar, 260).Value =
                    string.IsNullOrWhiteSpace(logoPath) ? (object)DBNull.Value : logoPath;

                con.Open();
                cmd.ExecuteNonQuery();
            }

            ShowAlert("success", "Saved. Your profile is submitted for approval.");
            LoadProfile();
        }

        private string RenderStatus(string status)
        {
            var s = (status ?? "Pending").Trim();
            var cls = "pending";
            if (s.Equals("Approved", StringComparison.OrdinalIgnoreCase)) cls = "approved";
            else if (s.Equals("Rejected", StringComparison.OrdinalIgnoreCase)) cls = "rejected";
            return $"<span class='badge {cls}'><i class='fa-solid fa-circle-info'></i> {s}</span>";
        }

        private void ShowAlert(string type, string msg)
        {
            var css = type == "success" ? "success" : "danger";
            litAlert.Text = $"<div class='alertx {css}'>{Server.HtmlEncode(msg)}</div>";
        }
    }
}
