using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data.SqlClient;
using System.Data;
using System.Linq;
using System.Web;
using System.Web.Script.Serialization;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace WebApplication1.Admin
{
    public partial class Dashboard : System.Web.UI.Page
    {
        public int CustomersCount { get; set; }
        public int ProvidersCount { get; set; }
        public int PendingProvidersCount { get; set; }
        public int AdminsCount { get; set; }

        protected void Page_Load(object sender, EventArgs e)
        {

            var role = (Session["Role"] ?? "").ToString();
            if (!role.Equals("Admin", StringComparison.OrdinalIgnoreCase))
            {
                Response.Redirect("~/Login.aspx");
                return;
            }

            if (!IsPostBack)
            {
                LoadKpis();
                LoadPendingProviders();
                LoadChart14Days();
                LoadLatestRequestsIfExists();
            }
        }

        private string Cs => ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;

        private void LoadKpis()
        {
            using (var con = new SqlConnection(Cs))
            using (var cmd = new SqlCommand(@"
SELECT
    SUM(CASE WHEN Role='Customer' THEN 1 ELSE 0 END) AS Customers,
    SUM(CASE WHEN Role='Provider' THEN 1 ELSE 0 END) AS Providers,
    SUM(CASE WHEN Role='Admin' THEN 1 ELSE 0 END) AS Admins
FROM dbo.Users;
", con))
            {
                con.Open();
                using (var r = cmd.ExecuteReader())
                {
                    if (r.Read())
                    {
                        CustomersCount = SafeInt(r["Customers"]);
                        ProvidersCount = SafeInt(r["Providers"]);
                        AdminsCount = SafeInt(r["Admins"]);
                    }
                }
            }


            if (TableExists("ProviderProfiles"))
            {
                using (var con = new SqlConnection(Cs))
                using (var cmd = new SqlCommand(@"SELECT COUNT(1) FROM dbo.ProviderProfiles WHERE Status='Pending';", con))
                {
                    con.Open();
                    PendingProvidersCount = Convert.ToInt32(cmd.ExecuteScalar());
                }
            }
            else
            {
                PendingProvidersCount = 0;
            }
        }

        private void LoadPendingProviders()
        {
            if (!TableExists("ProviderProfiles"))
            {
                pnlNoPending.Visible = true;
                return;
            }

            var dt = new DataTable();

            using (var con = new SqlConnection(Cs))
            using (var cmd = new SqlCommand(@"
SELECT TOP 8
    u.UserId,
    u.FullName,
    u.Email,
    u.CreatedAt
FROM dbo.ProviderProfiles p
JOIN dbo.Users u ON u.UserId = p.ProviderId
WHERE p.Status='Pending'
ORDER BY u.CreatedAt DESC;
", con))
            using (var da = new SqlDataAdapter(cmd))
            {
                da.Fill(dt);
            }

            if (dt.Rows.Count == 0)
            {
                pnlNoPending.Visible = true;
                rptPendingProviders.Visible = false;
                return;
            }

            pnlNoPending.Visible = false;
            rptPendingProviders.Visible = true;
            rptPendingProviders.DataSource = dt;
            rptPendingProviders.DataBind();
        }

        private void LoadChart14Days()
        {

            var labels = new string[14];
            var customers = new int[14];
            var providers = new int[14];

            DateTime today = DateTime.Today;
            for (int i = 0; i < 14; i++)
            {
                var day = today.AddDays(-(13 - i));
                labels[i] = day.ToString("MM-dd");
            }

            using (var con = new SqlConnection(Cs))
            using (var cmd = new SqlCommand(@"
;WITH Days AS (
    SELECT CAST(DATEADD(day, -13, CAST(GETDATE() as date)) as date) as D
    UNION ALL
    SELECT DATEADD(day, 1, D) FROM Days WHERE D < CAST(GETDATE() as date)
)
SELECT
    d.D as [Day],
    SUM(CASE WHEN u.Role='Customer' THEN 1 ELSE 0 END) as Customers,
    SUM(CASE WHEN u.Role='Provider' THEN 1 ELSE 0 END) as Providers
FROM Days d
LEFT JOIN dbo.Users u
    ON CAST(u.CreatedAt as date) = d.D
GROUP BY d.D
ORDER BY d.D
OPTION (MAXRECURSION 100);
", con))
            {
                con.Open();
                using (var r = cmd.ExecuteReader())
                {
                    int idx = 0;
                    while (r.Read() && idx < 14)
                    {
                        customers[idx] = SafeInt(r["Customers"]);
                        providers[idx] = SafeInt(r["Providers"]);
                        idx++;
                    }
                }
            }

            var js = new JavaScriptSerializer();
            hfChartLabels.Value = js.Serialize(labels);
            hfChartCustomers.Value = js.Serialize(customers);
            hfChartProviders.Value = js.Serialize(providers);
        }

        private void LoadLatestRequestsIfExists()
        {

            if (!TableExists("Requests"))
            {
                pnlNoRequests.Visible = true;
                gvRequests.Visible = false;
                return;
            }


            var dt = new DataTable();
            using (var con = new SqlConnection(Cs))
            using (var cmd = new SqlCommand(@"
SELECT TOP 10
    CreatedAt,
    CustomerName,
    ProviderName,
    ServiceName,
    Status
FROM dbo.Requests
ORDER BY CreatedAt DESC;
", con))
            using (var da = new SqlDataAdapter(cmd))
            {
                da.Fill(dt);
            }

            if (dt.Rows.Count == 0)
            {
                pnlNoRequests.Visible = true;
                gvRequests.Visible = false;
                return;
            }

            pnlNoRequests.Visible = false;
            gvRequests.Visible = true;
            gvRequests.DataSource = dt;
            gvRequests.DataBind();
        }

        private bool TableExists(string tableName)
        {
            using (var con = new SqlConnection(Cs))
            using (var cmd = new SqlCommand(@"
SELECT COUNT(1)
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA='dbo' AND TABLE_NAME=@T;
", con))
            {
                con.Open();
                cmd.Parameters.AddWithValue("@T", tableName);
                return Convert.ToInt32(cmd.ExecuteScalar()) > 0;
            }
        }

        private int SafeInt(object x)
        {
            if (x == null || x == DBNull.Value) return 0;
            int v;
            return int.TryParse(x.ToString(), out v) ? v : 0;
        }
    }
}