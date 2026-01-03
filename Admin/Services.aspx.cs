using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.IO;
using System.Linq;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace WebApplication1.Admin
{
    public partial class Services : Page
    {
        private string Cs => ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Page.Form != null) Page.Form.Enctype = "multipart/form-data";

            if (!IsPostBack)
            {
                BindCategoryFilters();
                BindServices();
            }
        }

        protected void btnFilter_Click(object sender, EventArgs e) => BindServices();

        protected void btnReset_Click(object sender, EventArgs e)
        {
            txtSearch.Text = "";
            ddlStatus.SelectedValue = "All";
            ddlCategoryFilter.SelectedValue = "0";
            BindServices();
        }

        protected void btnAddNew_Click(object sender, EventArgs e)
        {
            ClearModal();
            BindCategoriesToModal();
            litModalTitle.Text = "Add Service";
            ShowModal();
        }

        protected void rptServices_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            int id = Convert.ToInt32(e.CommandArgument);

            if (e.CommandName == "EditSvc")
            {
                ClearModal();
                BindCategoriesToModal();
                LoadServiceToModal(id);
                litModalTitle.Text = "Edit Service";
                ShowModal();
            }
            else if (e.CommandName == "DeleteSvc")
            {
                DeleteService(id);
                BindServices();
            }
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            try
            {
                int id = Convert.ToInt32(hfServiceId.Value);

                int categoryId = Convert.ToInt32(ddlCategory.SelectedValue);
                string name = (txtName.Text ?? "").Trim();
                string desc = (txtDescription.Text ?? "").Trim();
                bool isActive = chkActive.Checked;

                int sortOrder = 0; int.TryParse(txtSort.Text, out sortOrder);

                decimal? price = ParseNullableDecimal(txtPrice.Text);
                int? duration = ParseNullableInt(txtDuration.Text);

                if (categoryId <= 0 || string.IsNullOrWhiteSpace(name))
                {
                    ShowAlert("danger", "Please fill required fields.");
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

                    string folder = Server.MapPath("~/uploads/services/");
                    if (!Directory.Exists(folder)) Directory.CreateDirectory(folder);

                    string fileName = Guid.NewGuid().ToString("N") + ext;
                    fuImage.SaveAs(Path.Combine(folder, fileName));

                    DeleteOldImageIfAny(imagePath);
                    imagePath = "~/uploads/services/" + fileName;
                }

                if (id == 0)
                {
                    InsertService(categoryId, name, desc, imagePath, price, duration, isActive, sortOrder);
                    ShowAlert("success", "Service added successfully.");
                }
                else
                {
                    UpdateService(id, categoryId, name, desc, imagePath, price, duration, isActive, sortOrder);
                    ShowAlert("success", "Service updated successfully.");
                }

                BindServices();
            }
            catch (Exception ex)
            {
                ShowAlert("danger", "Save failed: " + ex.Message);
                ShowModal();
            }
        }


        private void BindCategoryFilters()
        {
            using (var con = new SqlConnection(Cs))
            using (var cmd = new SqlCommand("SELECT CategoryId, Name FROM dbo.Categories ORDER BY SortOrder, Name;", con))
            using (var da = new SqlDataAdapter(cmd))
            {
                var dt = new DataTable();
                da.Fill(dt);

                ddlCategoryFilter.DataSource = dt;
                ddlCategoryFilter.DataTextField = "Name";
                ddlCategoryFilter.DataValueField = "CategoryId";
                ddlCategoryFilter.DataBind();
            }

            ddlCategoryFilter.Items.Insert(0, new ListItem("All categories", "0"));
        }

        private void BindCategoriesToModal()
        {
            ddlCategory.Items.Clear();

            using (var con = new SqlConnection(Cs))
            using (var cmd = new SqlCommand("SELECT CategoryId, Name FROM dbo.Categories WHERE IsActive=1 ORDER BY SortOrder, Name;", con))
            using (var da = new SqlDataAdapter(cmd))
            {
                var dt = new DataTable();
                da.Fill(dt);

                ddlCategory.DataSource = dt;
                ddlCategory.DataTextField = "Name";
                ddlCategory.DataValueField = "CategoryId";
                ddlCategory.DataBind();
            }

            ddlCategory.Items.Insert(0, new ListItem("Select category...", "0"));
        }

        private void BindServices()
        {
            var dt = new DataTable();

            string q = (txtSearch.Text ?? "").Trim();
            string status = ddlStatus.SelectedValue;
            int catId = 0; int.TryParse(ddlCategoryFilter.SelectedValue, out catId);

            string sql = @"
SELECT s.ServiceId, s.CategoryId, c.Name AS CategoryName,
       s.Name, s.Description, s.ImagePath,
       s.StartingPrice, s.DurationMinutes,
       s.IsActive, s.SortOrder, s.CreatedAt
FROM dbo.Services s
INNER JOIN dbo.Categories c ON c.CategoryId = s.CategoryId
WHERE (@q='' OR s.Name LIKE '%' + @q + '%' OR s.Description LIKE '%' + @q + '%')
  AND (@catId=0 OR s.CategoryId=@catId)
  AND (@status='All'
       OR (@status='Active' AND s.IsActive=1)
       OR (@status='Inactive' AND s.IsActive=0))
ORDER BY c.SortOrder, c.Name, s.SortOrder, s.Name;";

            using (var con = new SqlConnection(Cs))
            using (var cmd = new SqlCommand(sql, con))
            using (var da = new SqlDataAdapter(cmd))
            {
                cmd.Parameters.AddWithValue("@q", q);
                cmd.Parameters.AddWithValue("@catId", catId);
                cmd.Parameters.AddWithValue("@status", status);
                da.Fill(dt);
            }

            litTotalServices.Text = $"{dt.Rows.Count} total";

            if (dt.Rows.Count == 0)
            {
                pnlEmpty.Visible = true;
                rptServices.Visible = false;
            }
            else
            {
                pnlEmpty.Visible = false;
                rptServices.Visible = true;
                rptServices.DataSource = dt;
                rptServices.DataBind();
            }
        }


        private void InsertService(int categoryId, string name, string desc, string imagePath, decimal? price, int? duration, bool isActive, int sortOrder)
        {
            using (var con = new SqlConnection(Cs))
            using (var cmd = new SqlCommand(@"
INSERT INTO dbo.Services (CategoryId, Name, Description, ImagePath, StartingPrice, DurationMinutes, IsActive, SortOrder)
VALUES (@CatId, @Name, @Desc, @Img, @Price, @Dur, @Active, @Sort);", con))
            {
                cmd.Parameters.AddWithValue("@CatId", categoryId);
                cmd.Parameters.AddWithValue("@Name", name);
                cmd.Parameters.AddWithValue("@Desc", (object)desc ?? DBNull.Value);
                cmd.Parameters.AddWithValue("@Img", string.IsNullOrWhiteSpace(imagePath) ? (object)DBNull.Value : imagePath);
                cmd.Parameters.AddWithValue("@Price", (object)price ?? DBNull.Value);
                cmd.Parameters.AddWithValue("@Dur", (object)duration ?? DBNull.Value);
                cmd.Parameters.AddWithValue("@Active", isActive);
                cmd.Parameters.AddWithValue("@Sort", sortOrder);

                con.Open();
                cmd.ExecuteNonQuery();
            }
        }

        private void UpdateService(int id, int categoryId, string name, string desc, string imagePath, decimal? price, int? duration, bool isActive, int sortOrder)
        {
            using (var con = new SqlConnection(Cs))
            using (var cmd = new SqlCommand(@"
UPDATE dbo.Services
SET CategoryId=@CatId,
    Name=@Name,
    Description=@Desc,
    ImagePath=@Img,
    StartingPrice=@Price,
    DurationMinutes=@Dur,
    IsActive=@Active,
    SortOrder=@Sort
WHERE ServiceId=@Id;", con))
            {
                cmd.Parameters.AddWithValue("@Id", id);
                cmd.Parameters.AddWithValue("@CatId", categoryId);
                cmd.Parameters.AddWithValue("@Name", name);
                cmd.Parameters.AddWithValue("@Desc", (object)desc ?? DBNull.Value);
                cmd.Parameters.AddWithValue("@Img", string.IsNullOrWhiteSpace(imagePath) ? (object)DBNull.Value : imagePath);
                cmd.Parameters.AddWithValue("@Price", (object)price ?? DBNull.Value);
                cmd.Parameters.AddWithValue("@Dur", (object)duration ?? DBNull.Value);
                cmd.Parameters.AddWithValue("@Active", isActive);
                cmd.Parameters.AddWithValue("@Sort", sortOrder);

                con.Open();
                cmd.ExecuteNonQuery();
            }
        }

        private void LoadServiceToModal(int id)
        {
            using (var con = new SqlConnection(Cs))
            using (var cmd = new SqlCommand(@"
SELECT ServiceId, CategoryId, Name, Description, ImagePath, StartingPrice, DurationMinutes, IsActive, SortOrder
FROM dbo.Services WHERE ServiceId=@Id;", con))
            {
                cmd.Parameters.AddWithValue("@Id", id);
                con.Open();

                using (var r = cmd.ExecuteReader())
                {
                    if (!r.Read()) return;

                    hfServiceId.Value = r["ServiceId"].ToString();
                    ddlCategory.SelectedValue = r["CategoryId"].ToString();

                    txtName.Text = r["Name"].ToString();
                    txtDescription.Text = r["Description"] == DBNull.Value ? "" : r["Description"].ToString();
                    hfExistingImage.Value = r["ImagePath"] == DBNull.Value ? "" : r["ImagePath"].ToString();

                    txtPrice.Text = r["StartingPrice"] == DBNull.Value ? "" : Convert.ToDecimal(r["StartingPrice"]).ToString("0.00");
                    txtDuration.Text = r["DurationMinutes"] == DBNull.Value ? "" : r["DurationMinutes"].ToString();

                    chkActive.Checked = r["IsActive"] != DBNull.Value && Convert.ToBoolean(r["IsActive"]);
                    txtSort.Text = r["SortOrder"] == DBNull.Value ? "0" : r["SortOrder"].ToString();
                }
            }
        }

        private void DeleteService(int id)
        {
            try
            {
                string img = "";

                using (var con = new SqlConnection(Cs))
                using (var cmd = new SqlCommand("SELECT ImagePath FROM dbo.Services WHERE ServiceId=@Id;", con))
                {
                    cmd.Parameters.AddWithValue("@Id", id);
                    con.Open();
                    var v = cmd.ExecuteScalar();
                    img = (v == null || v == DBNull.Value) ? "" : v.ToString();
                }

                using (var con = new SqlConnection(Cs))
                using (var cmd = new SqlCommand("DELETE FROM dbo.Services WHERE ServiceId=@Id;", con))
                {
                    cmd.Parameters.AddWithValue("@Id", id);
                    con.Open();
                    cmd.ExecuteNonQuery();
                }

                DeleteOldImageIfAny(img);
                ShowAlert("success", "Service deleted successfully.");
            }
            catch (Exception ex)
            {
                ShowAlert("danger", "Delete failed: " + ex.Message);
            }
        }


        private void ClearModal()
        {
            hfServiceId.Value = "0";
            hfExistingImage.Value = "";
            txtName.Text = "";
            txtDescription.Text = "";
            txtPrice.Text = "";
            txtDuration.Text = "";
            txtSort.Text = "0";
            chkActive.Checked = true;
        }

        private void ShowModal()
        {
            ScriptManager.RegisterStartupScript(this, GetType(), "showSvcModal",
                "setTimeout(function(){ var el=document.getElementById('svcModal'); if(!el) return; var m=bootstrap.Modal.getOrCreateInstance(el); m.show(); }, 50);",
                true);
        }

        private void ShowAlert(string type, string message)
        {
            phAlert.Visible = true;
            litAlert.Text = $"<div class='alert alert-{type} mb-0'>{Server.HtmlEncode(message)}</div>";
        }

        private void DeleteOldImageIfAny(string imagePath)
        {
            try
            {
                if (string.IsNullOrWhiteSpace(imagePath)) return;
                if (!imagePath.StartsWith("~/uploads/services/", StringComparison.OrdinalIgnoreCase)) return;

                string full = Server.MapPath(imagePath);
                if (File.Exists(full)) File.Delete(full);
            }
            catch { }
        }

        public string GetImageUrl(object imagePathObj)
        {
            string path = (imagePathObj == null) ? "" : imagePathObj.ToString();
            if (!string.IsNullOrWhiteSpace(path)) return ResolveUrl(path);

            return "data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='900' height='450'%3E%3Cdefs%3E%3ClinearGradient id='g' x1='0' y1='0' x2='1' y2='1'%3E%3Cstop offset='0' stop-color='%230ea5e9' stop-opacity='0.40'/%3E%3Cstop offset='1' stop-color='%236366f1' stop-opacity='0.22'/%3E%3C/linearGradient%3E%3C/defs%3E%3Crect width='100%25' height='100%25' fill='url(%23g)'/%3E%3Ctext x='50%25' y='55%25' font-size='44' text-anchor='middle' fill='white' font-family='Inter,Arial'%3EServiceHub%20Service%3C/text%3E%3C/svg%3E";
        }

        private decimal? ParseNullableDecimal(string s)
        {
            s = (s ?? "").Trim();
            if (s == "") return null;

            decimal v;
            if (decimal.TryParse(s, NumberStyles.Any, CultureInfo.InvariantCulture, out v)) return v;
            if (decimal.TryParse(s, out v)) return v;

            return null;
        }

        private int? ParseNullableInt(string s)
        {
            s = (s ?? "").Trim();
            if (s == "") return null;

            int v;
            if (int.TryParse(s, out v)) return v;
            return null;
        }
    }
}
