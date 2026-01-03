using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.IO;
using System.Linq;
using System.Web.UI;

namespace WebApplication1.Admin
{
    public partial class Categories : Page
    {
        private string Cs => ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {

            if (Page.Form != null) Page.Form.Enctype = "multipart/form-data";

            if (!IsPostBack)
            {
                BindCategories();
            }
        }

        protected void btnFilter_Click(object sender, EventArgs e)
        {
            BindCategories();
        }

        protected void btnClear_Click(object sender, EventArgs e)
        {
            txtSearch.Text = "";
            ddlStatus.SelectedValue = "All";
            BindCategories();
        }

        protected void btnAddNew_Click(object sender, EventArgs e)
        {
            ClearModal();
            litModalTitle.Text = "Add Category";
            ShowModal();
        }

        protected void rptCategories_ItemCommand(object source, System.Web.UI.WebControls.RepeaterCommandEventArgs e)
        {
            int id = Convert.ToInt32(e.CommandArgument);

            if (e.CommandName == "EditCat")
            {
                LoadCategoryToModal(id);
                litModalTitle.Text = "Edit Category";
                ShowModal();
            }
            else if (e.CommandName == "DeleteCat")
            {
                DeleteCategory(id);
                BindCategories();
            }
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            try
            {
                int id = Convert.ToInt32(hfCategoryId.Value);
                string name = (txtName.Text ?? "").Trim();
                string desc = (txtDescription.Text ?? "").Trim();
                bool isActive = chkActive.Checked;

                int sortOrder = 0;
                int.TryParse(txtSort.Text, out sortOrder);

                if (string.IsNullOrWhiteSpace(name))
                {
                    ShowAlert("danger", "Name is required.");
                    ShowModal();
                    return;
                }


                string imagePath = (hfExistingImage.Value ?? "").Trim();

                if (fuImage.HasFile)
                {

                    if (fuImage.PostedFile.ContentLength > (2 * 1024 * 1024))
                    {
                        ShowAlert("danger", "Image is too large. Max 2MB.");
                        ShowModal();
                        return;
                    }

                    string ext = Path.GetExtension(fuImage.FileName).ToLowerInvariant();
                    string[] allowed = { ".jpg", ".jpeg", ".png", ".webp" };
                    if (!allowed.Contains(ext))
                    {
                        ShowAlert("danger", "Invalid image type. Allowed: jpg, jpeg, png, webp.");
                        ShowModal();
                        return;
                    }

                    string folder = Server.MapPath("~/uploads/categories/");
                    if (!Directory.Exists(folder)) Directory.CreateDirectory(folder);

                    string fileName = Guid.NewGuid().ToString("N") + ext;
                    string fullPath = Path.Combine(folder, fileName);
                    fuImage.SaveAs(fullPath);


                    DeleteOldImageIfAny(imagePath);

                    imagePath = "~/uploads/categories/" + fileName;
                }

                if (id == 0)
                {
                    InsertCategory(name, desc, imagePath, isActive, sortOrder);
                    ShowAlert("success", "Category added successfully.");
                }
                else
                {
                    UpdateCategory(id, name, desc, imagePath, isActive, sortOrder);
                    ShowAlert("success", "Category updated successfully.");
                }

                BindCategories();
            }
            catch (Exception ex)
            {
                ShowAlert("danger", "Save failed: " + ex.Message);
                ShowModal();
            }
        }

        private void BindCategories()
        {
            var dt = new DataTable();

            string q = (txtSearch.Text ?? "").Trim();
            string status = ddlStatus.SelectedValue;

            bool servicesExists = TableExists("Services");

            string sql = servicesExists
                ? @"
SELECT c.CategoryId CategoryId, c.Name Name, c.Description Description, c.ImagePath ImagePath, c.IsActive IsActive, c.SortOrder SortOrder, c.CreatedAt,
       (SELECT COUNT(1) FROM dbo.Services s WHERE s.CategoryId = c.CategoryId) AS ServicesCount
FROM dbo.Categories c
WHERE (@q='' OR c.Name LIKE '%' + @q + '%' OR c.Description LIKE '%' + @q + '%')
  AND (@status='All'
       OR (@status='Active' AND c.IsActive=1)
       OR (@status='Inactive' AND c.IsActive=0))
ORDER BY c.SortOrder ASC, c.Name ASC;"
                : @"
SELECT c.CategoryId, c.Name, c.Description, c.ImagePath, c.IsActive, c.SortOrder, c.CreatedAt,
       0 AS ServicesCount
FROM dbo.Categories c
WHERE (@q='' OR c.Name LIKE '%' + @q + '%' OR c.Description LIKE '%' + @q + '%')
  AND (@status='All'
       OR (@status='Active' AND c.IsActive=1)
       OR (@status='Inactive' AND c.IsActive=0))
ORDER BY c.SortOrder ASC, c.Name ASC;";

            using (var con = new SqlConnection(Cs))
            using (var cmd = new SqlCommand(sql, con))
            using (var da = new SqlDataAdapter(cmd))
            {
                cmd.Parameters.AddWithValue("@q", q);
                cmd.Parameters.AddWithValue("@status", status);
                da.Fill(dt);
                litTotalCats.Text = $"{dt.Rows.Count} total";
            }

            if (dt.Rows.Count == 0)
            {
                pnlEmpty.Visible = true;
                rptCategories.Visible = false;
            }
            else
            {
                pnlEmpty.Visible = false;
                rptCategories.Visible = true;
                rptCategories.DataSource = dt;
                rptCategories.DataBind();
            }
        }

        private void InsertCategory(string name, string desc, string imagePath, bool isActive, int sortOrder)
        {
            using (var con = new SqlConnection(Cs))
            using (var cmd = new SqlCommand(@"
INSERT INTO dbo.Categories (Name, Description, ImagePath, IsActive, SortOrder)
VALUES (@Name, @Desc, @Img, @Active, @Sort);", con))
            {
                cmd.Parameters.AddWithValue("@Name", name);
                cmd.Parameters.AddWithValue("@Desc", (object)desc ?? DBNull.Value);
                cmd.Parameters.AddWithValue("@Img", string.IsNullOrWhiteSpace(imagePath) ? (object)DBNull.Value : imagePath);
                cmd.Parameters.AddWithValue("@Active", isActive);
                cmd.Parameters.AddWithValue("@Sort", sortOrder);

                con.Open();
                cmd.ExecuteNonQuery();
            }
        }

        private void UpdateCategory(int id, string name, string desc, string imagePath, bool isActive, int sortOrder)
        {
            using (var con = new SqlConnection(Cs))
            using (var cmd = new SqlCommand(@"
UPDATE dbo.Categories
SET Name=@Name,
    Description=@Desc,
    ImagePath=@Img,
    IsActive=@Active,
    SortOrder=@Sort
WHERE CategoryId=@Id;", con))
            {
                cmd.Parameters.AddWithValue("@Id", id);
                cmd.Parameters.AddWithValue("@Name", name);
                cmd.Parameters.AddWithValue("@Desc", (object)desc ?? DBNull.Value);
                cmd.Parameters.AddWithValue("@Img", string.IsNullOrWhiteSpace(imagePath) ? (object)DBNull.Value : imagePath);
                cmd.Parameters.AddWithValue("@Active", isActive);
                cmd.Parameters.AddWithValue("@Sort", sortOrder);

                con.Open();
                cmd.ExecuteNonQuery();
            }
        }

        private void LoadCategoryToModal(int id)
        {
            ClearModal();

            using (var con = new SqlConnection(Cs))
            using (var cmd = new SqlCommand(@"
SELECT CategoryId, Name, Description, ImagePath, IsActive, SortOrder
FROM dbo.Categories
WHERE CategoryId=@Id;", con))
            {
                cmd.Parameters.AddWithValue("@Id", id);
                con.Open();

                using (var r = cmd.ExecuteReader())
                {
                    if (r.Read())
                    {
                        hfCategoryId.Value = r["CategoryId"].ToString();
                        txtName.Text = r["Name"].ToString();
                        txtDescription.Text = (r["Description"] == DBNull.Value) ? "" : r["Description"].ToString();
                        chkActive.Checked = (r["IsActive"] != DBNull.Value) && Convert.ToBoolean(r["IsActive"]);
                        txtSort.Text = (r["SortOrder"] == DBNull.Value) ? "0" : r["SortOrder"].ToString();
                        hfExistingImage.Value = (r["ImagePath"] == DBNull.Value) ? "" : r["ImagePath"].ToString();
                    }
                }
            }
        }

        private void DeleteCategory(int id)
        {
            try
            {

                if (TableExists("Services"))
                {
                    using (var con = new SqlConnection(Cs))
                    using (var cmd = new SqlCommand("SELECT COUNT(1) FROM dbo.Services WHERE CategoryId=@Id;", con))
                    {
                        cmd.Parameters.AddWithValue("@Id", id);
                        con.Open();
                        int cnt = Convert.ToInt32(cmd.ExecuteScalar());
                        if (cnt > 0)
                        {
                            ShowAlert("warning", "Cannot delete category because it has services. Remove services first.");
                            return;
                        }
                    }
                }


                string img = "";
                using (var con = new SqlConnection(Cs))
                using (var cmd = new SqlCommand("SELECT ImagePath FROM dbo.Categories WHERE CategoryId=@Id;", con))
                {
                    cmd.Parameters.AddWithValue("@Id", id);
                    con.Open();
                    var v = cmd.ExecuteScalar();
                    img = (v == null || v == DBNull.Value) ? "" : v.ToString();
                }

                using (var con = new SqlConnection(Cs))
                using (var cmd = new SqlCommand("DELETE FROM dbo.Categories WHERE CategoryId=@Id;", con))
                {
                    cmd.Parameters.AddWithValue("@Id", id);
                    con.Open();
                    cmd.ExecuteNonQuery();
                }

                DeleteOldImageIfAny(img);
                ShowAlert("success", "Category deleted successfully.");
            }
            catch (Exception ex)
            {
                ShowAlert("danger", "Delete failed: " + ex.Message);
            }
        }

        private void DeleteOldImageIfAny(string imagePath)
        {
            try
            {
                if (string.IsNullOrWhiteSpace(imagePath)) return;

                // فقط احذف من uploads
                if (!imagePath.StartsWith("~/uploads/categories/", StringComparison.OrdinalIgnoreCase)) return;

                string full = Server.MapPath(imagePath);
                if (File.Exists(full)) File.Delete(full);
            }
            catch { /* ignore */ }
        }

        private void ClearModal()
        {
            hfCategoryId.Value = "0";
            hfExistingImage.Value = "";
            txtName.Text = "";
            txtDescription.Text = "";
            txtSort.Text = "0";
            chkActive.Checked = true;
        }

        private void ShowModal()
        {
            ScriptManager.RegisterStartupScript(this, GetType(), "showCatModal",
         "setTimeout(function(){ var el=document.getElementById('catModal'); if(!el) return; var m=bootstrap.Modal.getOrCreateInstance(el); m.show(); }, 50);",
         true);
        }

        private void ShowAlert(string type, string message)
        {

            phAlert.Visible = true;
            litAlert.Text = $"<div class='alert alert-{type} mb-0'>{Server.HtmlEncode(message)}</div>";
        }

        private bool TableExists(string tableName)
        {
            using (var con = new SqlConnection(Cs))
            using (var cmd = new SqlCommand(@"
SELECT COUNT(1)
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA='dbo' AND TABLE_NAME=@T;", con))
            {
                cmd.Parameters.AddWithValue("@T", tableName);
                con.Open();
                return Convert.ToInt32(cmd.ExecuteScalar()) > 0;
            }
        }


        public string GetImageUrl(object imagePathObj)
        {
            string path = (imagePathObj == null) ? "" : imagePathObj.ToString();
            if (!string.IsNullOrWhiteSpace(path)) return ResolveUrl(path);


            return "data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='900' height='450'%3E%3Cdefs%3E%3ClinearGradient id='g' x1='0' y1='0' x2='1' y2='1'%3E%3Cstop offset='0' stop-color='%234f46e5' stop-opacity='0.55'/%3E%3Cstop offset='1' stop-color='%2360a5fa' stop-opacity='0.25'/%3E%3C/linearGradient%3E%3C/defs%3E%3Crect width='100%25' height='100%25' fill='url(%23g)'/%3E%3Ctext x='50%25' y='55%25' font-size='44' text-anchor='middle' fill='white' font-family='Inter,Arial'%3EServiceHub%20Category%3C/text%3E%3C/svg%3E";
        }
    }
}
