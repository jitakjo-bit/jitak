using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Security.Cryptography;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace WebApplication1.Admin
{
    public partial class Users : Page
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
                BindUsers();
            }
        }

        protected void btnFilter_Click(object sender, EventArgs e) => BindUsers();

        protected void btnReset_Click(object sender, EventArgs e)
        {
            txtSearch.Text = "";
            ddlRole.SelectedValue = "All";
            ddlStatus.SelectedValue = "All";
            ddlProviderStatus.SelectedValue = "All";
            BindUsers();
        }

        protected void btnAddUser_Click(object sender, EventArgs e)
        {
            ClearUserModal(isCreate: true);
            litUserModalTitle.Text = "Add User";
            ShowUserModal();
        }

        protected void rptUsers_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (!Guid.TryParse((e.CommandArgument ?? "").ToString(), out var userId))
            {
                ShowAlert("danger", "Invalid user id.");
                return;
            }

            switch (e.CommandName)
            {
                case "EditUser":
                    LoadUserToModal(userId);
                    litUserModalTitle.Text = "Edit User";
                    ShowUserModal();
                    break;

                case "ToggleActive":
                    ToggleActive(userId);
                    BindUsers();
                    break;

                case "ResetPwdOpen":
                    hfPwdUserId.Value = userId.ToString();
                    txtPwd1.Text = "";
                    txtPwd2.Text = "";
                    ShowPwdModal();
                    break;
            }
        }

        protected void btnSaveUser_Click(object sender, EventArgs e)
        {
            try
            {
                var idStr = (hfUserId.Value ?? "").Trim();
                bool isCreate = string.IsNullOrWhiteSpace(idStr);

                string fullName = (txtFullName.Text ?? "").Trim();
                string email = (txtEmail.Text ?? "").Trim().ToLowerInvariant();
                string phone = (txtPhone.Text ?? "").Trim();
                string role = ddlEditRole.SelectedValue;
                bool isActive = chkEditActive.Checked;

                if (string.IsNullOrWhiteSpace(fullName) || string.IsNullOrWhiteSpace(email))
                {
                    ShowAlert("danger", "Please fill required fields.");
                    ShowUserModal();
                    return;
                }

                if (isCreate)
                {
                    string pwd = (txtNewPassword.Text ?? "");
                    if (pwd.Length < 6)
                    {
                        ShowAlert("danger", "Password must be at least 6 characters.");
                        ShowUserModal();
                        return;
                    }

                    Guid newId = Guid.NewGuid();
                    CreatePasswordHash(pwd, out byte[] hash, out byte[] salt, out int iter);

                    InsertUser(newId, fullName, email, phone, role, hash, salt, iter, isActive);

                    // if Provider -> create ProviderProfile as Pending
                    if (role.Equals("Provider", StringComparison.OrdinalIgnoreCase))
                        EnsureProviderProfile(newId);

                    ShowAlert("success", "User added successfully.");
                }
                else
                {
                    Guid userId = Guid.Parse(idStr);

                    UpdateUser(userId, fullName, email, phone, role, isActive);

                    if (role.Equals("Provider", StringComparison.OrdinalIgnoreCase))
                        EnsureProviderProfile(userId);

                    ShowAlert("success", "User updated successfully.");
                }

                BindUsers();
            }
            catch (SqlException ex)
            {
                // Unique email constraint often throws here
                ShowAlert("danger", "Database error: " + ex.Message);
                ShowUserModal();
            }
            catch (Exception ex)
            {
                ShowAlert("danger", "Save failed: " + ex.Message);
                ShowUserModal();
            }
        }

        protected void btnConfirmResetPwd_Click(object sender, EventArgs e)
        {
            try
            {
                if (!Guid.TryParse((hfPwdUserId.Value ?? ""), out var userId))
                {
                    ShowAlert("danger", "Invalid user id.");
                    return;
                }

                string pwd = (txtPwd1.Text ?? "");
                if (pwd.Length < 6)
                {

                    ShowAlert("danger", "Password must be at least 6 characters.");
                    ShowPwdModal();
                    return;
                }

                CreatePasswordHash(pwd, out byte[] hash, out byte[] salt, out int iter);

                using (var con = new SqlConnection(Cs))
                using (var cmd = new SqlCommand(@"
UPDATE dbo.Users
SET PasswordHash=@H, PasswordSalt=@S, PasswordIter=@I
WHERE UserId=@Id;", con))
                {
                    cmd.Parameters.Add("@Id", SqlDbType.UniqueIdentifier).Value = userId;
                    cmd.Parameters.Add("@H", SqlDbType.VarBinary, 64).Value = hash;
                    cmd.Parameters.Add("@S", SqlDbType.VarBinary, 32).Value = salt;
                    cmd.Parameters.Add("@I", SqlDbType.Int).Value = iter;

                    con.Open();
                    cmd.ExecuteNonQuery();
                }

                ShowAlert("success", "Password reset successfully.");
                BindUsers();
            }
            catch (Exception ex)
            {
                ShowAlert("danger", "Reset failed: " + ex.Message);
                ShowPwdModal();
            }
        }

        private void BindUsers()
        {
            string q = (txtSearch.Text ?? "").Trim();
            string role = ddlRole.SelectedValue;
            string status = ddlStatus.SelectedValue;
            string pstatus = ddlProviderStatus.SelectedValue;

            var dt = new DataTable();

            string sql = @"
SELECT
    u.UserId, u.FullName, u.Email, u.Phone, u.Role, u.IsActive, u.CreatedAt,
    p.Status AS ProviderStatus
FROM dbo.Users u
LEFT JOIN dbo.ProviderProfiles p ON p.ProviderUserId = u.UserId
WHERE
    (@q='' OR u.FullName LIKE '%' + @q + '%'
          OR u.Email LIKE '%' + @q + '%'
          OR ISNULL(u.Phone,'') LIKE '%' + @q + '%')
AND (@role='All' OR u.Role=@role)
AND (@status='All'
     OR (@status='Active' AND u.IsActive=1)
     OR (@status='Inactive' AND u.IsActive=0))
AND (@pstatus='All' OR (u.Role='Provider' AND ISNULL(p.Status,'Pending')=@pstatus))
ORDER BY u.CreatedAt DESC;";

            using (var con = new SqlConnection(Cs))
            using (var cmd = new SqlCommand(sql, con))
            using (var da = new SqlDataAdapter(cmd))
            {
                cmd.Parameters.AddWithValue("@q", q);
                cmd.Parameters.AddWithValue("@role", role);
                cmd.Parameters.AddWithValue("@status", status);
                cmd.Parameters.AddWithValue("@pstatus", pstatus);
                da.Fill(dt);
            }

            litTotalUsers.Text = $"{dt.Rows.Count} total";

            if (dt.Rows.Count == 0)
            {
                pnlEmpty.Visible = true;
                rptUsers.Visible = false;
            }
            else
            {
                pnlEmpty.Visible = false;
                rptUsers.Visible = true;
                rptUsers.DataSource = dt;
                rptUsers.DataBind();
            }
        }

        private void InsertUser(Guid id, string fullName, string email, string phone, string role,
            byte[] hash, byte[] salt, int iter, bool isActive)
        {
            using (var con = new SqlConnection(Cs))
            using (var cmd = new SqlCommand(@"
INSERT INTO dbo.Users (UserId, FullName, Email, Phone, Role, PasswordHash, PasswordSalt, PasswordIter, IsActive)
VALUES (@Id, @FullName, @Email, @Phone, @Role, @Hash, @Salt, @Iter, @Active);", con))
            {
                cmd.Parameters.Add("@Id", SqlDbType.UniqueIdentifier).Value = id;
                cmd.Parameters.Add("@FullName", SqlDbType.NVarChar, 200).Value = fullName;
                cmd.Parameters.Add("@Email", SqlDbType.NVarChar, 200).Value = email;
                cmd.Parameters.Add("@Phone", SqlDbType.NVarChar, 50).Value = string.IsNullOrWhiteSpace(phone) ? (object)DBNull.Value : phone;
                cmd.Parameters.Add("@Role", SqlDbType.NVarChar, 20).Value = role;

                cmd.Parameters.Add("@Hash", SqlDbType.VarBinary, 64).Value = hash;
                cmd.Parameters.Add("@Salt", SqlDbType.VarBinary, 32).Value = salt;
                cmd.Parameters.Add("@Iter", SqlDbType.Int).Value = iter;

                cmd.Parameters.Add("@Active", SqlDbType.Bit).Value = isActive;

                con.Open();
                cmd.ExecuteNonQuery();
            }
        }

        private void UpdateUser(Guid id, string fullName, string email, string phone, string role, bool isActive)
        {
            using (var con = new SqlConnection(Cs))
            using (var cmd = new SqlCommand(@"
UPDATE dbo.Users
SET FullName=@FullName,
    Email=@Email,
    Phone=@Phone,
    Role=@Role,
    IsActive=@Active
WHERE UserId=@Id;", con))
            {
                cmd.Parameters.Add("@Id", SqlDbType.UniqueIdentifier).Value = id;
                cmd.Parameters.Add("@FullName", SqlDbType.NVarChar, 200).Value = fullName;
                cmd.Parameters.Add("@Email", SqlDbType.NVarChar, 200).Value = email;
                cmd.Parameters.Add("@Phone", SqlDbType.NVarChar, 50).Value = string.IsNullOrWhiteSpace(phone) ? (object)DBNull.Value : phone;
                cmd.Parameters.Add("@Role", SqlDbType.NVarChar, 20).Value = role;
                cmd.Parameters.Add("@Active", SqlDbType.Bit).Value = isActive;

                con.Open();
                cmd.ExecuteNonQuery();
            }
        }

        private void LoadUserToModal(Guid userId)
        {
            ClearUserModal(isCreate: false);

            using (var con = new SqlConnection(Cs))
            using (var cmd = new SqlCommand(@"
SELECT UserId, FullName, Email, Phone, Role, IsActive
FROM dbo.Users WHERE UserId=@Id;", con))
            {
                cmd.Parameters.Add("@Id", SqlDbType.UniqueIdentifier).Value = userId;
                con.Open();

                using (var r = cmd.ExecuteReader())
                {
                    if (!r.Read()) return;

                    hfUserId.Value = r["UserId"].ToString();
                    txtFullName.Text = r["FullName"].ToString();
                    txtEmail.Text = r["Email"].ToString();
                    txtPhone.Text = r["Phone"] == DBNull.Value ? "" : r["Phone"].ToString();
                    ddlEditRole.SelectedValue = r["Role"].ToString();
                    chkEditActive.Checked = Convert.ToBoolean(r["IsActive"]);
                }
            }
        }

        private void ToggleActive(Guid userId)
        {
            using (var con = new SqlConnection(Cs))
            using (var cmd = new SqlCommand(@"
UPDATE dbo.Users
SET IsActive = CASE WHEN IsActive=1 THEN 0 ELSE 1 END
WHERE UserId=@Id;", con))
            {
                cmd.Parameters.Add("@Id", SqlDbType.UniqueIdentifier).Value = userId;
                con.Open();
                cmd.ExecuteNonQuery();
            }

            ShowAlert("success", "User status updated.");
        }

        private void EnsureProviderProfile(Guid providerUserId)
        {
            using (var con = new SqlConnection(Cs))
            using (var cmd = new SqlCommand(@"
IF NOT EXISTS (SELECT 1 FROM dbo.ProviderProfiles WHERE ProviderUserId=@Id)
BEGIN
    INSERT INTO dbo.ProviderProfiles (ProviderUserId, Status)
    VALUES (@Id, 'Pending');
END", con))
            {
                cmd.Parameters.Add("@Id", SqlDbType.UniqueIdentifier).Value = providerUserId;
                con.Open();
                cmd.ExecuteNonQuery();
            }
        }

        private void ClearUserModal(bool isCreate)
        {
            hfUserId.Value = isCreate ? "" : hfUserId.Value;

            txtFullName.Text = "";
            txtEmail.Text = "";
            txtPhone.Text = "";
            ddlEditRole.SelectedValue = "Customer";
            chkEditActive.Checked = true;

            txtNewPassword.Text = "";
            txtConfirmPassword.Text = "";

            phCreatePassword.Visible = isCreate;
        }

        private void ShowUserModal()
        {
            ScriptManager.RegisterStartupScript(this, GetType(), "showUserModal",
                "setTimeout(function(){ var el=document.getElementById('userModal'); if(!el) return; var m=bootstrap.Modal.getOrCreateInstance(el); m.show(); }, 50);",
                true);
        }

        private void ShowPwdModal()
        {
            ScriptManager.RegisterStartupScript(this, GetType(), "showPwdModal",
                "setTimeout(function(){ var el=document.getElementById('pwdModal'); if(!el) return; var m=bootstrap.Modal.getOrCreateInstance(el); m.show(); }, 50);",
                true);
        }

        private void ShowAlert(string type, string message)
        {
            phAlert.Visible = true;
            litAlert.Text = $"<div class='alert alert-{type} mb-0'>{Server.HtmlEncode(message)}</div>";
        }

        // ===== Password hashing (PBKDF2) =====
        private static void CreatePasswordHash(string password, out byte[] hash, out byte[] salt, out int iterations)
        {
            iterations = 100_000;
            salt = new byte[32];
            using (var rng = RandomNumberGenerator.Create()) rng.GetBytes(salt);

            using (var pbkdf2 = new Rfc2898DeriveBytes(password, salt, iterations, HashAlgorithmName.SHA256))
            {
                hash = pbkdf2.GetBytes(64);
            }
        }

        // ===== Helpers for ASPX binding =====
        public string GetInitial(object fullNameObj)
        {
            var s = (fullNameObj ?? "").ToString().Trim();
            return string.IsNullOrWhiteSpace(s) ? "U" : s.Substring(0, 1).ToUpper();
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

        public string RoleBadgeClass(object roleObj)
        {
            var s = (roleObj ?? "").ToString().Trim().ToLower();
            if (s == "admin") return "b-admin";
            if (s == "provider") return "b-provider";
            return "b-customer";
        }

        public string ActiveBadgeClass(object isActiveObj)
        {
            bool active = false;
            if (isActiveObj != null && isActiveObj != DBNull.Value) active = Convert.ToBoolean(isActiveObj);
            return active ? "b-active" : "b-inactive";
        }

        public string ProviderStatusBadgeClass(object statusObj)
        {
            var s = (statusObj == null || statusObj == DBNull.Value) ? "pending" : statusObj.ToString().Trim().ToLower();
            if (s == "approved") return "b-approved";
            if (s == "rejected") return "b-rejected";
            return "b-pending";
        }
    }
}
