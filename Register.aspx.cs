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
    public partial class Register : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            UnobtrusiveValidationMode = System.Web.UI.UnobtrusiveValidationMode.None;
            ToggleProviderPanel();
        }

        protected void rblRole_SelectedIndexChanged(object sender, EventArgs e)
        {
            ToggleProviderPanel();
        }

        protected void btnRegister_Click(object sender, EventArgs e)
        {
            pnlError.Visible = false;
            pnlSuccess.Visible = false;

            Page.Validate();
            if (!Page.IsValid)
            {
                ShowError("Please fix the highlighted errors and try again.");
                return;
            }

            if (!chkTerms.Checked)
            {
                ShowError("You must agree to the Terms and Privacy Policy.");
                return;
            }

            string role = rblRole.SelectedValue;
            string fullName = txtFullName.Text.Trim();
            string email = txtEmail.Text.Trim().ToLowerInvariant();
            string phone = txtPhone.Text.Trim();
            string password = txtPassword.Text;

            if (password.Length < 8)
            {
                ShowError("Password must be at least 8 characters.");
                return;
            }

            try
            {

                byte[] salt = GenerateSalt(16);
                int iterations = 120_000;
                byte[] hash = HashPasswordPBKDF2(password, salt, iterations, 64);


                string cs = ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;

                using (var con = new SqlConnection(cs))
                {
                    con.Open();
                    using (var tx = con.BeginTransaction())
                    {

                        using (var cmdCheck = new SqlCommand("SELECT COUNT(1) FROM dbo.Users WHERE Email=@Email", con, tx))
                        {
                            cmdCheck.Parameters.Add("@Email", SqlDbType.NVarChar, 200).Value = email;
                            int exists = Convert.ToInt32(cmdCheck.ExecuteScalar());
                            if (exists > 0)
                            {
                                tx.Rollback();
                                ShowError("This email is already registered. Please login or use another email.");
                                return;
                            }
                        }


                        Guid newUserId = Guid.NewGuid();


                        using (var cmd = new SqlCommand(@"
INSERT INTO dbo.Users (UserId, FullName, Email, Phone, Role, PasswordHash, PasswordSalt, PasswordIter)
VALUES (@UserId, @FullName, @Email, @Phone, @Role, @Hash, @Salt, @Iter);
", con, tx))
                        {
                            cmd.Parameters.Add("@UserId", SqlDbType.UniqueIdentifier).Value = newUserId;
                            cmd.Parameters.Add("@FullName", SqlDbType.NVarChar, 120).Value = fullName;
                            cmd.Parameters.Add("@Email", SqlDbType.NVarChar, 200).Value = email;

                            if (string.IsNullOrWhiteSpace(phone))
                                cmd.Parameters.Add("@Phone", SqlDbType.NVarChar, 30).Value = DBNull.Value;
                            else
                                cmd.Parameters.Add("@Phone", SqlDbType.NVarChar, 30).Value = phone;

                            cmd.Parameters.Add("@Role", SqlDbType.NVarChar, 20).Value = role;
                            cmd.Parameters.Add("@Hash", SqlDbType.VarBinary, 64).Value = hash;
                            cmd.Parameters.Add("@Salt", SqlDbType.VarBinary, 16).Value = salt;
                            cmd.Parameters.Add("@Iter", SqlDbType.Int).Value = iterations;

                            cmd.ExecuteNonQuery();
                        }

                        // if provider -> insert provider profile
                        if (role == "Provider")
                        {
                            using (var cmdProv = new SqlCommand(@"
INSERT INTO dbo.ProviderProfiles (ProviderId, DisplayName, Bio, Status)
VALUES (@ProviderId, @DisplayName, @Bio, 'Pending');
", con, tx))
                            {
                                cmdProv.Parameters.Add("@ProviderId", SqlDbType.UniqueIdentifier).Value = newUserId;
                                cmdProv.Parameters.Add("@DisplayName", SqlDbType.NVarChar, 160).Value = fullName;
                                cmdProv.Parameters.Add("@Bio", SqlDbType.NVarChar, 600).Value = DBNull.Value;
                                cmdProv.ExecuteNonQuery();
                            }
                        }

                        tx.Commit();
                    }
                }

                pnlSuccess.Visible = true;
                lblSuccess.Text = (role == "Provider")
                    ? "Your provider account was created successfully. Status: <b>Pending approval</b>."
                    : "Your account was created successfully. You can now <b>login</b>.";


                txtFullName.Text = "";
                txtEmail.Text = "";
                txtPhone.Text = "";
                txtPassword.Text = "";
                txtConfirm.Text = "";
                chkTerms.Checked = false;
            }
            catch (Exception ex)
            {
                ShowError("Registration failed. Please try again. Details: " + Server.HtmlEncode(ex.Message));
            }
        }

        private void ToggleProviderPanel()
        {
            pnlProviderExtra.Visible = (rblRole.SelectedValue == "Provider");
        }

        private void ShowError(string msg)
        {
            lblError.Text = msg;
            pnlError.Visible = true;
        }


        private static byte[] GenerateSalt(int size)
        {
            var salt = new byte[size];
            using (var rng = RandomNumberGenerator.Create())
                rng.GetBytes(salt);
            return salt;
        }

        private static byte[] HashPasswordPBKDF2(string password, byte[] salt, int iterations, int outputBytes)
        {
            using (var pbkdf2 = new Rfc2898DeriveBytes(password, salt, iterations, HashAlgorithmName.SHA256))
                return pbkdf2.GetBytes(outputBytes);
        }
    }
}