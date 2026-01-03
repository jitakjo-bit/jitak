<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Dashboard.aspx.cs" MasterPageFile="~/Admin/AdminMaster.Master" Inherits="WebApplication1.Admin.Dashboard" %>

<asp:Content ID="TitleC" ContentPlaceHolderID="TitleContent" runat="server">
    Admin Dashboard | JITAK
</asp:Content>

<asp:Content ID="MainC" ContentPlaceHolderID="MainContent" runat="server">

    <div class="page-head reveal">
        <div>
            <div class="eyebrow">Overview</div>
            <h1 class="page-title">Dashboard</h1>
            <div class="page-subtitle">Manage categories, services, providers, and users in one place.</div>
        </div>

        <div class="d-flex gap-2 flex-wrap">
            <a class="btn btn-primary btn-soft" href="Categories.aspx">
                <i class="fa-solid fa-plus me-2"></i> Add Category
            </a>
            <a class="btn btn-primary btn-soft" href="Services.aspx">
                <i class="fa-solid fa-plus me-2"></i> Add Service
            </a>
            <a class="btn btn-outline-light" href="Providers.aspx">
                <i class="fa-solid fa-user-check me-2"></i> Approvals
            </a>
        </div>
    </div>

 
    <div class="row g-3 mt-2">
        <div class="col-12 col-md-6 col-xl-3">
            <div class="kpi-card reveal" data-countup="1">
                <div class="kpi-icon"><i class="fa-solid fa-user"></i></div>
                <div class="kpi-meta">
                    <div class="kpi-label">Customers</div>
                    <div class="kpi-value" data-target="<%= CustomersCount %>">0</div>
                </div>
            </div>
        </div>

        <div class="col-12 col-md-6 col-xl-3">
            <div class="kpi-card reveal" data-countup="1">
                <div class="kpi-icon"><i class="fa-solid fa-user-gear"></i></div>
                <div class="kpi-meta">
                    <div class="kpi-label">Providers</div>
                    <div class="kpi-value" data-target="<%= ProvidersCount %>">0</div>
                </div>
            </div>
        </div>

        <div class="col-12 col-md-6 col-xl-3">
            <div class="kpi-card reveal kpi-warn" data-countup="1">
                <div class="kpi-icon"><i class="fa-solid fa-hourglass-half"></i></div>
                <div class="kpi-meta">
                    <div class="kpi-label">Pending Approvals</div>
                    <div class="kpi-value" data-target="<%= PendingProvidersCount %>">0</div>
                </div>
            </div>
        </div>

        <div class="col-12 col-md-6 col-xl-3">
            <div class="kpi-card reveal" data-countup="1">
                <div class="kpi-icon"><i class="fa-solid fa-user-shield"></i></div>
                <div class="kpi-meta">
                    <div class="kpi-label">Admins</div>
                    <div class="kpi-value" data-target="<%= AdminsCount %>">0</div>
                </div>
            </div>
        </div>
    </div>
 
    <div class="row g-3 mt-1">

        <div class="col-12 col-xl-7">
            <div class="card-glass reveal">
                <div class="card-head">
                    <div>
                        <div class="card-title">Registrations (last 14 days)</div>
                        <div class="card-sub">Customers vs Providers</div>
                    </div>
                    <span class="chip">Live</span>
                </div>

                <div class="card-body">
                    <canvas id="chartRegs" height="120"></canvas>
                    <asp:HiddenField ID="hfChartLabels" runat="server" />
                    <asp:HiddenField ID="hfChartCustomers" runat="server" />
                    <asp:HiddenField ID="hfChartProviders" runat="server" />
                </div>
            </div>
        </div>

        <div class="col-12 col-xl-5">
            <div class="card-glass reveal">
                <div class="card-head">
                    <div>
                        <div class="card-title">Pending provider approvals</div>
                        <div class="card-sub">Approve or reject providers</div>
                    </div>
                    <a class="btn btn-outline-light btn-sm" href="~/Admin/Providers.aspx">
                        View all
                    </a>
                </div>

                <div class="card-body">
                    <asp:Repeater ID="rptPendingProviders" runat="server">
                        <HeaderTemplate>
                            <div class="list">
                        </HeaderTemplate>

                        <ItemTemplate>
                            <div class="list-row">
                                <div class="list-avatar"><i class="fa-solid fa-user"></i></div>
                                <div class="flex-grow-1">
                                    <div class="fw-semibold"><%# Eval("FullName") %></div>
                                    <div class="small text-muted2"><%# Eval("Email") %></div>
                                    <div class="tiny text-muted2">Requested: <%# Eval("CreatedAt", "{0:yyyy-MM-dd HH:mm}") %></div>
                                </div>

                                <div class="d-flex gap-2">
                                    <a class="btn btn-success btn-sm"
                                       href='<%# "~/Admin/Providers.aspx?approve=" + Eval("UserId") %>'>
                                        Approve
                                    </a>
                                    <a class="btn btn-danger btn-sm"
                                       href='<%# "~/Admin/Providers.aspx?reject=" + Eval("UserId") %>'>
                                        Reject
                                    </a>
                                </div>
                            </div>
                        </ItemTemplate>

                        <FooterTemplate>
                            </div>
                        </FooterTemplate>
                    </asp:Repeater>

                    <asp:Panel ID="pnlNoPending" runat="server" Visible="false" CssClass="empty-state">
                        <i class="fa-solid fa-circle-check"></i>
                        <div class="fw-semibold mt-2">No pending approvals</div>
                        <div class="text-muted2 small">All providers are reviewed.</div>
                    </asp:Panel>

                </div>
            </div>
        </div>

    </div>
 
    <div class="card-glass reveal mt-3">
        <div class="card-head">
            <div>
                <div class="card-title">Latest Requests</div>
                <div class="card-sub">Most recent service requests</div>
            </div>
        </div>

        <div class="card-body p-0">
            <asp:GridView ID="gvRequests" runat="server" CssClass="table table-dark table-hover mb-0"
                AutoGenerateColumns="false" GridLines="None">
                <Columns>
                    <asp:BoundField DataField="CreatedAt" HeaderText="Created" DataFormatString="{0:yyyy-MM-dd HH:mm}" />
                    <asp:BoundField DataField="CustomerName" HeaderText="Customer" />
                    <asp:BoundField DataField="ProviderName" HeaderText="Provider" />
                    <asp:BoundField DataField="ServiceName" HeaderText="Service" />
                    <asp:TemplateField HeaderText="Status">
                        <ItemTemplate>
                            <span class='status-pill status-<%# Eval("Status") %>'><%# Eval("Status") %></span>
                        </ItemTemplate>
                    </asp:TemplateField>
                </Columns>
            </asp:GridView>

            <asp:Panel ID="pnlNoRequests" runat="server" Visible="false" CssClass="p-4">
                <div class="empty-state">
                    <i class="fa-regular fa-folder-open"></i>
                    <div class="fw-semibold mt-2">No requests yet</div>
                    <div class="text-muted2 small">Requests will appear here once users start booking services.</div>
                </div>
            </asp:Panel>
        </div>
    </div>

</asp:Content>

<asp:Content ID="ScriptsC" ContentPlaceHolderID="ScriptsContent" runat="server">
    <script>
         
        window.__chartLabels = JSON.parse(document.getElementById("<%= hfChartLabels.ClientID %>").value || "[]");
        window.__chartCustomers = JSON.parse(document.getElementById("<%= hfChartCustomers.ClientID %>").value || "[]");
        window.__chartProviders = JSON.parse(document.getElementById("<%= hfChartProviders.ClientID %>").value || "[]");
    </script>
</asp:Content>
