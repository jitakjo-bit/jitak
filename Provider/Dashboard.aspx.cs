using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Linq;

namespace WebApplication1.Provider
{
    public partial class Dashboard : System.Web.UI.Page
    {
        private string Cs => ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
                LoadDashboard();
        }

        private Guid GetUserIdOrRedirect()
        {
            var obj = Session["UserId"];
            if (obj is Guid g) return g;

            if (Guid.TryParse(obj?.ToString(), out var id)) return id;

            Response.Redirect("~/Login.aspx");
            return Guid.Empty;
        }

        private void LoadDashboard()
        {
            var userId = GetUserIdOrRedirect();
            if (userId == Guid.Empty) return;

            var fullName = (Session["FullName"] ?? "Provider").ToString();
            litHello.Text = $"Welcome, {Server.HtmlEncode(fullName)}";


            var status = GetProviderApprovalStatus(userId);
            litApproval.Text = RenderApprovalBadge(status);

            litActiveServices.Text = GetActiveServicesCount(userId).ToString();


            var reqTable = DetectRequestsTable();
            pnlMissingRequestsTable.Visible = string.IsNullOrEmpty(reqTable);

            int pending = 0, accepted = 0, completed = 0;

            if (!string.IsNullOrEmpty(reqTable))
            {
                var cols = GetColumns(reqTable);

                var providerCol = PickColumn(cols, "ProviderUserId", "ProviderId");
                var statusCol = PickColumn(cols, "Status", "RequestStatus");
                var createdCol = PickColumn(cols, "CreatedAt", "CreatedOn", "RequestDate");

                if (providerCol != null && statusCol != null)
                {
                    pending = CountByStatuses(reqTable, providerCol, statusCol, userId, new[] { "Pending", "New" });
                    accepted = CountByStatuses(reqTable, providerCol, statusCol, userId, new[] { "Accepted", "InProgress", "Approved" });
                    completed = CountByStatuses(reqTable, providerCol, statusCol, userId, new[] { "Completed", "Done", "Closed" });
                }

                BindLatest(reqTable, cols, userId);
            }
            else
            {
                pnlNoLatest.Visible = true;
                rptLatest.DataSource = null;
                rptLatest.DataBind();
            }

            litPending.Text = pending.ToString();
            litAccepted.Text = accepted.ToString();
            litCompleted.Text = completed.ToString();

            litChartData.Text = $@"<script>
                window.__dashData = {{ pending:{pending}, accepted:{accepted}, completed:{completed} }};
            </script>";
        }


        private string GetProviderApprovalStatus(Guid providerUserId)
        {
            if (!TableExists("dbo.ProviderProfiles")) return "Pending";

            using (var con = new SqlConnection(Cs))
            using (var cmd = new SqlCommand(@"SELECT TOP 1 Status FROM dbo.ProviderProfiles WHERE ProviderUserId=@id;", con))
            {
                cmd.Parameters.Add("@id", SqlDbType.UniqueIdentifier).Value = providerUserId;
                con.Open();
                return (cmd.ExecuteScalar() ?? "Pending").ToString();
            }
        }

        private string RenderApprovalBadge(string status)
        {
            var s = (status ?? "Pending").Trim();
            var cls = "pending";
            if (s.Equals("Approved", StringComparison.OrdinalIgnoreCase)) cls = "approved";
            else if (s.Equals("Rejected", StringComparison.OrdinalIgnoreCase)) cls = "rejected";

            return $"<span class='badge {cls}'><i class='fa-solid fa-circle-info'></i> Approval: {Server.HtmlEncode(s)}</span>";
        }

        private int GetActiveServicesCount(Guid providerUserId)
        {
            if (!TableExists("dbo.ProviderServices")) return 0;

            using (var con = new SqlConnection(Cs))
            using (var cmd = new SqlCommand(@"
                SELECT COUNT(*)
                FROM dbo.ProviderServices
                WHERE ProviderUserId=@id AND IsActive=1;", con))
            {
                cmd.Parameters.Add("@id", SqlDbType.UniqueIdentifier).Value = providerUserId;
                con.Open();
                return Convert.ToInt32(cmd.ExecuteScalar());
            }
        }


        private string DetectRequestsTable()
        {

            var candidates = new[]
            {
                "dbo.ServiceRequests",
                "dbo.Requests",
                "dbo.Bookings",
                "dbo.Orders"
            };

            return candidates.FirstOrDefault(TableExists);
        }

        private int CountByStatuses(string table, string providerCol, string statusCol, Guid providerId, string[] statuses)
        {
            var inList = string.Join(",", statuses.Select((_, i) => $"@s{i}"));

            var sql = $@"
                SELECT COUNT(*)
                FROM {table}
                WHERE [{providerCol}] = @pid
                  AND LTRIM(RTRIM(CAST([{statusCol}] AS nvarchar(50)))) IN ({inList});";

            using (var con = new SqlConnection(Cs))
            using (var cmd = new SqlCommand(sql, con))
            {
                cmd.Parameters.Add("@pid", SqlDbType.UniqueIdentifier).Value = providerId;
                for (int i = 0; i < statuses.Length; i++)
                    cmd.Parameters.AddWithValue($"@s{i}", statuses[i]);

                con.Open();
                return Convert.ToInt32(cmd.ExecuteScalar());
            }
        }


        private void BindLatest(string table, System.Collections.Generic.Dictionary<string, (string TypeName, bool IsNullable)> cols, Guid providerId)
        {
            var providerCol = PickColumn(cols, "ProviderUserId", "ProviderId");
            var statusCol = PickColumn(cols, "Status", "RequestStatus");
            var createdCol = PickColumn(cols, "CreatedAt", "CreatedOn", "RequestDate");
            var idCol = PickColumn(cols, "RequestId", "Id");
            var customerCol = PickColumn(cols, "CustomerUserId", "CustomerId", "UserId");
            var serviceCol = PickColumn(cols, "ServiceId");


            var priceCol = PickColumn(cols, "TotalPrice", "Price", "Amount");

            if (providerCol == null || statusCol == null || createdCol == null || idCol == null)
            {
                pnlNoLatest.Visible = true;
                rptLatest.DataSource = null;
                rptLatest.DataBind();
                return;
            }


            var canJoinUsers = TableExists("dbo.Users") && customerCol != null;
            var canJoinServices = TableExists("dbo.Services") && serviceCol != null;


            string userNameCol = null;
            if (canJoinUsers)
            {
                var ucols = GetColumns("dbo.Users");
                userNameCol = PickColumn(ucols, "FullName", "Name");
            }

            string svcNameCol = null;
            if (canJoinServices)
            {
                var scols = GetColumns("dbo.Services");
                svcNameCol = PickColumn(scols, "Title", "Name", "ServiceName");
            }

            var sql = $@"
                SELECT TOP 6
                    CAST(r.[{idCol}] AS nvarchar(100)) AS RequestId,
                    {(canJoinUsers && userNameCol != null ? $"ISNULL(u.[{userNameCol}], 'Customer')" : "'Customer'")} AS CustomerName,
                    {(canJoinServices && svcNameCol != null ? $"ISNULL(s.[{svcNameCol}], 'Service')" : "'Service'")} AS ServiceName,
                    CAST(r.[{statusCol}] AS nvarchar(50)) AS StatusText,
                    r.[{createdCol}] AS CreatedAt,
                    {(priceCol != null ? $"r.[{priceCol}]" : "NULL")} AS PriceVal
                FROM {table} r
                {(canJoinUsers && userNameCol != null ? $"LEFT JOIN dbo.Users u ON u.UserId = r.[{customerCol}]" : "")}
                {(canJoinServices && svcNameCol != null ? $"LEFT JOIN dbo.Services s ON s.ServiceId = r.[{serviceCol}]" : "")}
                WHERE r.[{providerCol}] = @pid
                ORDER BY r.[{createdCol}] DESC;";

            var dt = new DataTable();

            using (var con = new SqlConnection(Cs))
            using (var cmd = new SqlCommand(sql, con))
            {
                cmd.Parameters.Add("@pid", SqlDbType.UniqueIdentifier).Value = providerId;
                using (var da = new SqlDataAdapter(cmd))
                    da.Fill(dt);
            }

            dt.Columns.Add("Ref", typeof(string));
            dt.Columns.Add("StatusHtml", typeof(string));
            dt.Columns.Add("CreatedAtText", typeof(string));
            dt.Columns.Add("PriceText", typeof(string));

            foreach (DataRow row in dt.Rows)
            {
                var rid = row["RequestId"]?.ToString() ?? "";
                row["Ref"] = rid.Length > 8 ? rid.Substring(0, 8) : rid;

                var st = (row["StatusText"]?.ToString() ?? "Pending").Trim();
                row["StatusHtml"] = RenderStatusPill(st);

                if (row["CreatedAt"] == DBNull.Value)
                    row["CreatedAtText"] = "—";
                else
                    row["CreatedAtText"] = Convert.ToDateTime(row["CreatedAt"]).ToString("yyyy-MM-dd HH:mm");

                if (row["PriceVal"] == DBNull.Value || row["PriceVal"] == null)
                    row["PriceText"] = "—";
                else
                    row["PriceText"] = Convert.ToDecimal(row["PriceVal"]).ToString("0.##");
            }

            pnlNoLatest.Visible = dt.Rows.Count == 0;
            rptLatest.DataSource = dt;
            rptLatest.DataBind();
        }

        private string RenderStatusPill(string status)
        {
            var s = (status ?? "").Trim().ToLowerInvariant();
            var cls = "pending";

            if (s.Contains("accept") || s.Contains("progress") || s.Contains("approve")) cls = "accepted";
            else if (s.Contains("complete") || s.Contains("done") || s.Contains("close")) cls = "completed";
            else if (s.Contains("reject") || s.Contains("cancel")) cls = "rejected";
            else cls = "pending";

            var safe = Server.HtmlEncode(status);
            return $"<span class='pill {cls}'>{safe}</span>";
        }


        private bool TableExists(string fullName)
        {
            using (var con = new SqlConnection(Cs))
            using (var cmd = new SqlCommand(@"SELECT IIF(OBJECT_ID(@t,'U') IS NULL, 0, 1);", con))
            {
                cmd.Parameters.Add("@t", SqlDbType.NVarChar, 200).Value = fullName;
                con.Open();
                return Convert.ToInt32(cmd.ExecuteScalar()) == 1;
            }
        }

        private System.Collections.Generic.Dictionary<string, (string TypeName, bool IsNullable)> GetColumns(string tableName)
        {
            var dict = new System.Collections.Generic.Dictionary<string, (string, bool)>(StringComparer.OrdinalIgnoreCase);

            using (var con = new SqlConnection(Cs))
            using (var cmd = new SqlCommand(@"
                SELECT c.name AS ColumnName, t.name AS TypeName, c.is_nullable
                FROM sys.columns c
                INNER JOIN sys.types t ON c.user_type_id = t.user_type_id
                WHERE c.object_id = OBJECT_ID(@tbl);", con))
            {
                cmd.Parameters.Add("@tbl", SqlDbType.NVarChar, 200).Value = tableName;

                con.Open();
                using (var r = cmd.ExecuteReader())
                {
                    while (r.Read())
                    {
                        var col = r["ColumnName"].ToString();
                        var type = r["TypeName"].ToString();
                        var nullable = Convert.ToBoolean(r["is_nullable"]);
                        dict[col] = (type, nullable);
                    }
                }
            }

            return dict;
        }

        private string PickColumn(System.Collections.Generic.Dictionary<string, (string TypeName, bool IsNullable)> cols, params string[] candidates)
        {
            foreach (var c in candidates)
                if (cols.ContainsKey(c)) return c;
            return null;
        }
    }
}
