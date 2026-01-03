using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data.SqlClient;
using System.Data;
using System.Linq;
using System.Security.Cryptography;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace WebApplication1
{
    public partial class Login : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {

            UnobtrusiveValidationMode = System.Web.UI.UnobtrusiveValidationMode.None;
        }

        protected void btnLogin_Click(object sender, EventArgs e)
        {
            pnlError.Visible = false;
            pnlSuccess.Visible = false;

            Page.Validate();
            if (!Page.IsValid)
            {
                ShowError("Please fix the highlighted errors and try again.");
                return;
            }

            string email = (txtEmail.Text ?? "").Trim().ToLowerInvariant();
            string password = txtPassword.Text ?? "";

            try
            {
                string cs = ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;

                using (var con = new SqlConnection(cs))
                {
                    con.Open();

                    using (var cmd = new SqlCommand(@"
SELECT TOP 1 UserId, FullName, Role, IsActive, PasswordHash, PasswordSalt, PasswordIter
FROM dbo.Users
WHERE Email = @Email
", con))
                    {
                        cmd.Parameters.Add("@Email", SqlDbType.NVarChar, 200).Value = email;

                        using (var r = cmd.ExecuteReader())
                        {
                            if (!r.Read())
                            {
                                ShowError("Invalid email or password.");
                                return;
                            }

                            bool isActive = r["IsActive"] != DBNull.Value && Convert.ToBoolean(r["IsActive"]);
                            if (!isActive)
                            {
                                ShowError("Your account is disabled. Please contact support.");
                                return;
                            }


                            byte[] dbHash = (byte[])r["PasswordHash"];
                            byte[] dbSalt = (byte[])r["PasswordSalt"];
                            int dbIter = Convert.ToInt32(r["PasswordIter"]);


                            byte[] computed = HashPasswordPBKDF2(password, dbSalt, dbIter, dbHash.Length);

                            if (!ConstantTimeEquals(dbHash, computed))
                            {
                                ShowError("Invalid email or password.");
                                return;
                            }


                            string userIdStr = r["UserId"].ToString();
                            string fullName = r["FullName"].ToString();
                            string role = r["Role"].ToString();

                            Session["UserId"] = userIdStr;
                            Session["FullName"] = fullName;
                            Session["Role"] = role;


                            if (chkRemember.Checked)
                            {
                                var cookie = new System.Web.HttpCookie("SH_REMEMBER", userIdStr);
                                cookie.Expires = DateTime.Now.AddDays(14);
                                cookie.HttpOnly = true;
                                Response.Cookies.Add(cookie);
                            }


                            RedirectByRole(role);
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                ShowError("Login failed. Details: " + Server.HtmlEncode(ex.Message));
            }
        }

        private void RedirectByRole(string role)
        {
            role = (role ?? "").Trim();

            if (role.Equals("admin", StringComparison.OrdinalIgnoreCase))
                Response.Redirect("Admin/Dashboard.aspx");
            else if (role.Equals("Provider", StringComparison.OrdinalIgnoreCase))
                Response.Redirect("Provider/Dashboard.aspx");
            else
                Response.Redirect("Customer/Explore.aspx");
        }


        private void ShowError(string msg)
        {
            lblError.Text = msg;
            pnlError.Visible = true;
        }


        private static byte[] HashPasswordPBKDF2(string password, byte[] salt, int iterations, int outputBytes)
        {
            using (var pbkdf2 = new Rfc2898DeriveBytes(password, salt, iterations, HashAlgorithmName.SHA256))
            {
                return pbkdf2.GetBytes(outputBytes);
            }
        }


        private static bool ConstantTimeEquals(byte[] a, byte[] b)
        {
            if (a == null || b == null || a.Length != b.Length) return false;

            int diff = 0;
            for (int i = 0; i < a.Length; i++)
                diff |= a[i] ^ b[i];

            return diff == 0;
        }
    }
}