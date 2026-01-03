using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace WebApplication1.Admin
{
    public partial class Providers : Page
    {
        private string Cs => ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            // Admin only
            var role = (Session["Role"] ?? "").ToString();
            if (!role.Equals("Admin", StringComparison.OrdinalIgnoreCase))
            {
                Response.Redirect("~/Login.aspx");
                return;
            }

            if (!IsPostBack)
            {
                BindProviders();
            }
        }

        protected void btnFilter_Click(object sender, EventArgs e) => BindProviders();

        protected void btnReset_Click(object sender, EventArgs e)
        {
            txtSearch.Text = "";
            ddlStatus.SelectedValue = "All";
            BindProviders();
        }

        protected void rptProviders_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (!Guid.TryParse((e.CommandArgument ?? "").ToString(), out var providerUserId))
            {
                ShowAlert("danger", "Invalid provider id.");
                return;
            }

            if (e.CommandName == "Approve")
            {
                UpdateStatus(providerUserId, "Approved", null);
                ShowAlert("success", "Provider approved.");
                BindProviders();
            }
            else if (e.CommandName == "RejectOpen")
            {
                hfRejectId.Value = providerUserId.ToString();
                txtRejectNotes.Text = "";
                ShowRejectModal();
            }
            else if (e.CommandName == "BackToPending")
            {
                UpdateStatus(providerUserId, "Pending", null);
                ShowAlert("success", "Moved back to Pending.");
                BindProviders();
            }
        }

        protected void btnConfirmReject_Click(object sender, EventArgs e)
        {
            if (!Guid.TryParse((hfRejectId.Value ?? "").ToString(), out var providerUserId))
            {
                ShowAlert("danger", "Invalid provider id.");
                return;
            }

            string notes = (txtRejectNotes.Text ?? "").Trim();
            if (string.IsNullOrWhiteSpace(notes))
            {
                ShowRejectModal();
                return;
            }

            UpdateStatus(providerUserId, "Rejected", notes);
            ShowAlert("success", "Provider rejected.");
            BindProviders();
        }

        private void BindProviders()
        {
            string q = (txtSearch.Text ?? "").Trim();
            string status = ddlStatus.SelectedValue;

            var dt = new DataTable();

            string sql = @"
SELECT
    p.ProviderUserId,
    u.FullName,
    u.Email,
    u.Phone,
    ISNULL(p.BusinessName,'-') AS BusinessName,
    ISNULL(p.City,'-') AS City,
    p.Status,
    p.RequestedAt
FROM dbo.ProviderProfiles p
INNER JOIN dbo.Users u ON u.UserId = p.ProviderUserId
WHERE u.Role = 'Provider'
  AND (@q='' OR u.FullName LIKE '%' + @q + '%'
            OR u.Email LIKE '%' + @q + '%'
            OR u.Phone LIKE '%' + @q + '%'
            OR ISNULL(p.BusinessName,'') LIKE '%' + @q + '%'
            OR ISNULL(p.City,'') LIKE '%' + @q + '%')
  AND (@status='All' OR p.Status = @status)
ORDER BY
    CASE p.Status WHEN 'Pending' THEN 0 WHEN 'Approved' THEN 1 ELSE 2 END,
    p.RequestedAt DESC;";

            using (var con = new SqlConnection(Cs))
            using (var cmd = new SqlCommand(sql, con))
            using (var da = new SqlDataAdapter(cmd))
            {
                cmd.Parameters.AddWithValue("@q", q);
                cmd.Parameters.AddWithValue("@status", status);
                da.Fill(dt);
            }

            litTotal.Text = $"{dt.Rows.Count} total";

            if (dt.Rows.Count == 0)
            {
                pnlEmpty.Visible = true;
                rptProviders.Visible = false;
            }
            else
            {
                pnlEmpty.Visible = false;
                rptProviders.Visible = true;
                rptProviders.DataSource = dt;
                rptProviders.DataBind();
            }
        }

        private void UpdateStatus(Guid providerUserId, string status, string notes)
        {
            Guid? adminId = null;
            if (Guid.TryParse((Session["UserId"] ?? "").ToString(), out var a)) adminId = a;

            using (var con = new SqlConnection(Cs))
            using (var cmd = new SqlCommand(@"
UPDATE dbo.ProviderProfiles
SET Status = @Status,
    ReviewedAt = CASE WHEN @Status='Pending' THEN NULL ELSE SYSDATETIME() END,
    ReviewedBy = CASE WHEN @Status='Pending' THEN NULL ELSE @AdminId END,
    ReviewNotes = CASE WHEN @Status='Rejected' THEN @Notes ELSE NULL END
WHERE ProviderUserId = @Id;", con))
            {
                cmd.Parameters.AddWithValue("@Id", providerUserId);
                cmd.Parameters.AddWithValue("@Status", status);
                cmd.Parameters.AddWithValue("@AdminId", (object)adminId ?? DBNull.Value);
                cmd.Parameters.AddWithValue("@Notes", string.IsNullOrWhiteSpace(notes) ? (object)DBNull.Value : notes);

                con.Open();
                cmd.ExecuteNonQuery();
            }
        }

        private void ShowRejectModal()
        {
            ScriptManager.RegisterStartupScript(this, GetType(), "showReject",
                "setTimeout(function(){ var el=document.getElementById('rejectModal'); if(!el) return; var m=bootstrap.Modal.getOrCreateInstance(el); m.show(); }, 50);",
                true);
        }

        private void ShowAlert(string type, string message)
        {
            phAlert.Visible = true;
            litAlert.Text = $"<div class='alert alert-{type} mb-0'>{Server.HtmlEncode(message)}</div>";
        }

        // ===== Helpers for ASPX binding =====
        public string GetInitial(object fullNameObj)
        {
            var s = (fullNameObj ?? "").ToString().Trim();
            return string.IsNullOrWhiteSpace(s) ? "P" : s.Substring(0, 1).ToUpper();
        }

        public string StatusBadgeClass(object statusObj)
        {
            var s = (statusObj ?? "").ToString().Trim().ToLower();
            if (s == "approved") return "b-approved";
            if (s == "rejected") return "b-rejected";
            return "b-pending";
        }

        public string FormatDate(object dtObj)
        {
            if (dtObj == null || dtObj == DBNull.Value) return "-";
            return Convert.ToDateTime(dtObj).ToString("yyyy-MM-dd");
        }

        public string ShortId(object idObj)
        {
            var s = (idObj ?? "").ToString();
            return s.Length >= 8 ? s.Substring(0, 8) : s;
        }
    }
}
