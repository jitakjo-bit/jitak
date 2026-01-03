using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Security.Cryptography;

namespace WebApplication1.Customer
{
    public partial class Profile : System.Web.UI.Page
    {
        private string Cs => ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                RequireRole("Customer");
                LoadUser();
            }
        }

        private void RequireRole(string requiredRole)
        {
            var role = (Session["Role"] ?? "").ToString();
            if (!role.Equals(requiredRole, StringComparison.OrdinalIgnoreCase))
            {
                Response.Redirect("~/Login.aspx");
            }
        }

        private Guid GetUserIdOrRedirect()
        {
            if (Session["UserId"] == null)
            {
                Response.Redirect("~/Login.aspx");
                return Guid.Empty;
            }

            if (Session["UserId"] is Guid g) return g;

            if (Guid.TryParse(Session["UserId"].ToString(), out Guid parsed))
                return parsed;

            Response.Redirect("~/Login.aspx");
            return Guid.Empty;
        }

        private void LoadUser()
        {
            var userId = GetUserIdOrRedirect();
            if (userId == Guid.Empty) return;

            using (var con = new SqlConnection(Cs))
            using (var cmd = new SqlCommand(@"
                SELECT FullName, Email, Phone
                FROM dbo.Users
                WHERE UserId = @id;", con))
            {
                cmd.Parameters.Add("@id", SqlDbType.UniqueIdentifier).Value = userId;

                con.Open();
                using (var r = cmd.ExecuteReader())
                {
                    if (!r.Read())
                    {
                        ShowAlert("danger", "User not found.");
                        return;
                    }

                    txtFullName.Text = (r["FullName"] ?? "").ToString();
                    txtEmail.Text = (r["Email"] ?? "").ToString();
                    txtPhone.Text = (r["Phone"] ?? "").ToString();
                }
            }
        }

        protected void btnSaveProfile_Click(object sender, EventArgs e)
        {
            var userId = GetUserIdOrRedirect();
            if (userId == Guid.Empty) return;

            var fullName = (txtFullName.Text ?? "").Trim();
            var phone = (txtPhone.Text ?? "").Trim();

            if (fullName.Length < 2)
            {
                ShowAlert("danger", "Please enter your full name.");
                return;
            }

            using (var con = new SqlConnection(Cs))
            using (var cmd = new SqlCommand(@"
                UPDATE dbo.Users
                SET FullName = @n,
                    Phone = @p
                WHERE UserId = @id;", con))
            {
                cmd.Parameters.Add("@id", SqlDbType.UniqueIdentifier).Value = userId;
                cmd.Parameters.Add("@n", SqlDbType.NVarChar, 150).Value = fullName;
                cmd.Parameters.Add("@p", SqlDbType.NVarChar, 30).Value = (object)phone ?? DBNull.Value;

                con.Open();
                cmd.ExecuteNonQuery();
            }

            Session["FullName"] = fullName;
            ShowAlert("success", "Profile updated successfully.");
        }

        protected void btnChangePassword_Click(object sender, EventArgs e)
        {
            var userId = GetUserIdOrRedirect();
            if (userId == Guid.Empty) return;

            var current = (txtCurrentPassword.Text ?? "");
            var pwd = (txtNewPassword.Text ?? "");
            var confirm = (txtConfirmPassword.Text ?? "");

            if (pwd.Length < 8)
            {
                ShowAlert("danger", "New password must be at least 8 characters.");
                return;
            }
            if (!pwd.Equals(confirm))
            {
                ShowAlert("danger", "Password confirmation does not match.");
                return;
            }

            byte[] oldHash = null, oldSalt = null;
            int oldIter = 0;

            using (var con = new SqlConnection(Cs))
            using (var cmd = new SqlCommand(@"
                SELECT PasswordHash, PasswordSalt, PasswordIter
                FROM dbo.Users
                WHERE UserId = @id;", con))
            {
                cmd.Parameters.Add("@id", SqlDbType.UniqueIdentifier).Value = userId;

                con.Open();
                using (var r = cmd.ExecuteReader())
                {
                    if (!r.Read())
                    {
                        ShowAlert("danger", "User not found.");
                        return;
                    }

                    if (r["PasswordHash"] == DBNull.Value || r["PasswordSalt"] == DBNull.Value || r["PasswordIter"] == DBNull.Value)
                    {
                        ShowAlert("danger", "Password is not set for this account. Please contact admin.");
                        return;
                    }

                    oldHash = (byte[])r["PasswordHash"];
                    oldSalt = (byte[])r["PasswordSalt"];
                    oldIter = Convert.ToInt32(r["PasswordIter"]);
                }
            }

            if (!VerifyPassword(current, oldHash, oldSalt, oldIter))
            {
                ShowAlert("danger", "Current password is incorrect.");
                return;
            }

            CreatePasswordHash(pwd, out byte[] newHash, out byte[] newSalt, out int newIter);

            using (var con = new SqlConnection(Cs))
            using (var cmd = new SqlCommand(@"
                UPDATE dbo.Users
                SET PasswordHash = @h,
                    PasswordSalt = @s,
                    PasswordIter = @i
                WHERE UserId = @id;", con))
            {
                cmd.Parameters.Add("@id", SqlDbType.UniqueIdentifier).Value = userId;
                cmd.Parameters.Add("@h", SqlDbType.VarBinary, 64).Value = newHash;
                cmd.Parameters.Add("@s", SqlDbType.VarBinary, 32).Value = newSalt;
                cmd.Parameters.Add("@i", SqlDbType.Int).Value = newIter;

                con.Open();
                cmd.ExecuteNonQuery();
            }

            txtCurrentPassword.Text = "";
            txtNewPassword.Text = "";
            txtConfirmPassword.Text = "";

            ShowAlert("success", "Password updated successfully.");
        }

        private void ShowAlert(string type, string message)
        {

            var css = type == "success" ? "p-alert p-alert-success" : "p-alert p-alert-danger";
            litAlert.Text = $"<div class='{css}'><i class='fa-solid fa-circle-info me-2'></i>{Server.HtmlEncode(message)}</div>";
        }


        private void CreatePasswordHash(string password, out byte[] hash, out byte[] salt, out int iter)
        {
            iter = 120000;
            salt = new byte[32];
            using (var rng = RandomNumberGenerator.Create())
                rng.GetBytes(salt);

            using (var pbkdf2 = new Rfc2898DeriveBytes(password, salt, iter, HashAlgorithmName.SHA256))
                hash = pbkdf2.GetBytes(64);
        }

        private bool VerifyPassword(string password, byte[] storedHash, byte[] storedSalt, int iter)
        {
            using (var pbkdf2 = new Rfc2898DeriveBytes(password, storedSalt, iter, HashAlgorithmName.SHA256))
            {
                var computed = pbkdf2.GetBytes(64);
                return FixedTimeEquals(computed, storedHash);
            }
        }

        private bool FixedTimeEquals(byte[] a, byte[] b)
        {
            if (a == null || b == null || a.Length != b.Length) return false;
            int diff = 0;
            for (int i = 0; i < a.Length; i++) diff |= a[i] ^ b[i];
            return diff == 0;
        }
    }
}
