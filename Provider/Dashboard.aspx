<%@ Page Title="Provider Dashboard" Language="C#" AutoEventWireup="true"
    MasterPageFile="~/Provider/ProviderMaster.Master"
    CodeBehind="Dashboard.aspx.cs"
    Inherits="WebApplication1.Provider.Dashboard" %>

<asp:Content ID="cHead" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
        .wrap{max-width:1200px;margin:0 auto}
        .hero{
            display:flex;gap:14px;align-items:flex-end;justify-content:space-between;flex-wrap:wrap;
            padding:16px;border-radius:18px;
            border:1px solid rgba(255,255,255,.10);
            background: rgba(255,255,255,.06);
            backdrop-filter: blur(10px);
            box-shadow: 0 18px 55px rgba(0,0,0,.35);
            animation: fadeUp .45s ease both;
        }
        @keyframes fadeUp{from{opacity:0;transform:translateY(10px)}to{opacity:1;transform:none}}
        .hero h1{margin:0;font-size:34px;letter-spacing:-.02em}
        .muted{opacity:.75}
        .badge{
            display:inline-flex;align-items:center;gap:8px;
            padding:8px 12px;border-radius:999px;font-size:12px;
            border:1px solid rgba(255,255,255,.12);
            background: rgba(255,255,255,.06);
        }
        .badge.pending{border-color:rgba(234,179,8,.35);background:rgba(234,179,8,.14)}
        .badge.approved{border-color:rgba(34,197,94,.35);background:rgba(34,197,94,.14)}
        .badge.rejected{border-color:rgba(239,68,68,.35);background:rgba(239,68,68,.14)}

        .grid{
            display:grid;
            grid-template-columns: repeat(4, minmax(0, 1fr));
            gap:14px;
            margin-top:14px;
        }
        @media(max-width:1100px){.grid{grid-template-columns:repeat(2,1fr)}}
        @media(max-width:640px){.grid{grid-template-columns:1fr}}

        .kpi{
            border-radius:18px;
            border:1px solid rgba(255,255,255,.10);
            background: rgba(255,255,255,.06);
            backdrop-filter: blur(10px);
            box-shadow: 0 18px 55px rgba(0,0,0,.30);
            padding:14px;
            position:relative;
            overflow:hidden;
            opacity:0; transform: translateY(12px) scale(.99);
            transition: .55s ease;
        }
        .kpi.show{opacity:1; transform:none}
        .kpi:before{
            content:"";
            position:absolute; inset:-40%;
            background:
                radial-gradient(circle at 30% 20%, rgba(79,107,255,.28), transparent 55%),
                radial-gradient(circle at 70% 40%, rgba(13,148,136,.18), transparent 60%);
            filter: blur(18px);
            opacity:.9;
        }
        .kpi > *{position:relative}
        .kpi-top{display:flex;align-items:center;justify-content:space-between;gap:12px}
        .icon{
            width:42px;height:42px;border-radius:14px;
            display:grid;place-items:center;
            border:1px solid rgba(255,255,255,.12);
            background: rgba(0,0,0,.16);
        }
        .kpi-title{font-size:12px;opacity:.78;margin:0}
        .kpi-val{font-size:30px;font-weight:900;margin:2px 0 0;letter-spacing:-.02em}
        .kpi-sub{margin:10px 0 0;font-size:12px;opacity:.75}

        .two{
            display:grid;
            grid-template-columns: 1.3fr .7fr;
            gap:14px;
            margin-top:14px;
        }
        @media(max-width:1000px){.two{grid-template-columns:1fr}}

        .card{
            border-radius:18px;
            border:1px solid rgba(255,255,255,.10);
            background: rgba(255,255,255,.06);
            backdrop-filter: blur(10px);
            box-shadow: 0 18px 55px rgba(0,0,0,.30);
            padding:14px;
            animation: fadeUp .45s ease both;
        }
        .card h2{margin:0 0 10px;font-size:16px}
        .chartbox{height:280px}

        .alertx{
            border-radius:16px;
            border:1px solid rgba(234,179,8,.35);
            background: rgba(234,179,8,.14);
            padding:12px;
            margin-top:14px;
        }

        table{width:100%;border-collapse:separate;border-spacing:0 10px}
        th{opacity:.75;text-align:left;padding:8px 10px;font-size:12px}
        td{
            padding:10px;
            border:1px solid rgba(255,255,255,.10);
            background: rgba(0,0,0,.10);
        }
        tr td:first-child{border-radius:14px 0 0 14px}
        tr td:last-child{border-radius:0 14px 14px 0}
        .pill{
            display:inline-flex;align-items:center;gap:6px;
            padding:6px 10px;border-radius:999px;font-size:12px;
            border:1px solid rgba(255,255,255,.12);
            background: rgba(255,255,255,.06);
        }
        .pill.pending{border-color:rgba(234,179,8,.35);background:rgba(234,179,8,.14)}
        .pill.accepted{border-color:rgba(59,130,246,.35);background:rgba(59,130,246,.14)}
        .pill.completed{border-color:rgba(34,197,94,.35);background:rgba(34,197,94,.14)}
        .pill.rejected{border-color:rgba(239,68,68,.35);background:rgba(239,68,68,.14)}
        .actions{display:flex;gap:10px;flex-wrap:wrap;margin-top:10px}
        .btnx{
            display:inline-flex;align-items:center;gap:8px;
            padding:10px 12px;border-radius:14px;
            border:1px solid rgba(255,255,255,.12);
            background: rgba(255,255,255,.06);
            color:#eaf1ff;
            text-decoration:none;
            transition:.18s ease;
        }
        .btnx:hover{transform:translateY(-1px);background: rgba(255,255,255,.09)}
        .btnx.primary{background: rgba(79,107,255,.20); border-color: rgba(79,107,255,.35)}
    </style>
</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">
    <div class="wrap">

        <div class="hero">
            <div>
                <h1><asp:Literal ID="litHello" runat="server" /></h1>
                <div class="muted">Here’s an overview of your activity and services.</div>
            </div>
            <div>
                <asp:Literal ID="litApproval" runat="server" />
            </div>
        </div>

        <asp:Panel ID="pnlMissingRequestsTable" runat="server" Visible="false" CssClass="alertx">
            <b>Notice:</b> Requests table is not created yet. KPI values for requests are shown as 0.
            <div class="muted" style="margin-top:6px">Once we create the requests/booking table, this dashboard will automatically show real stats.</div>
        </asp:Panel>

   
        <div class="grid" id="kpiGrid">
            <div class="kpi js-reveal">
                <div class="kpi-top">
                    <div>
                        <p class="kpi-title">Active services</p>
                        <div class="kpi-val"><asp:Literal ID="litActiveServices" runat="server" Text="0" /></div>
                    </div>
                    <div class="icon"><i class="fa-solid fa-briefcase"></i></div>
                </div>
                <div class="kpi-sub">Services you currently offer (active).</div>
            </div>

            <div class="kpi js-reveal">
                <div class="kpi-top">
                    <div>
                        <p class="kpi-title">Pending requests</p>
                        <div class="kpi-val"><asp:Literal ID="litPending" runat="server" Text="0" /></div>
                    </div>
                    <div class="icon"><i class="fa-regular fa-hourglass-half"></i></div>
                </div>
                <div class="kpi-sub">Requests waiting for your decision.</div>
            </div>

            <div class="kpi js-reveal">
                <div class="kpi-top">
                    <div>
                        <p class="kpi-title">Accepted / in progress</p>
                        <div class="kpi-val"><asp:Literal ID="litAccepted" runat="server" Text="0" /></div>
                    </div>
                    <div class="icon"><i class="fa-solid fa-bolt"></i></div>
                </div>
                <div class="kpi-sub">Requests you accepted.</div>
            </div>

            <div class="kpi js-reveal">
                <div class="kpi-top">
                    <div>
                        <p class="kpi-title">Completed</p>
                        <div class="kpi-val"><asp:Literal ID="litCompleted" runat="server" Text="0" /></div>
                    </div>
                    <div class="icon"><i class="fa-solid fa-circle-check"></i></div>
                </div>
                <div class="kpi-sub">Successfully completed jobs.</div>
            </div>
        </div>

        <div class="two"> 
            <div class="card">
                <h2>Requests overview</h2>
                <div class="muted" style="margin-bottom:10px">Pending vs Accepted vs Completed</div>
                <div class="chartbox">
                    <canvas id="reqChart"></canvas>
                </div>
                <asp:Literal ID="litChartData" runat="server" />
            </div>
 
            <div class="card">
                <h2>Quick actions</h2>
                <div class="muted">Go to the most important pages quickly.</div>

                <div class="actions">
                    <a class="btnx primary" href="MyServices.aspx"><i class="fa-solid fa-briefcase"></i> My Services</a>
                    <a class="btnx" href="Requests.aspx"><i class="fa-solid fa-inbox"></i> Requests</a>
                    <a class="btnx" href="Profile.aspx"><i class="fa-solid fa-id-card"></i> Profile</a>
                </div>

                <div style="margin-top:14px">
                    <div class="muted" style="font-size:12px">Tip</div>
                    <div>Make sure you add pricing in <b>My Services</b> so customers can find you.</div>
                </div>
            </div>
        </div>

 
        <div class="card" style="margin-top:14px">
            <h2>Latest requests</h2>
            <div class="muted" style="margin-bottom:8px">Your most recent requests (top 6).</div>

            <asp:Repeater ID="rptLatest" runat="server">
                <HeaderTemplate>
                    <table>
                        <thead>
                            <tr>
                                <th>Ref</th>
                                <th>Customer</th>
                                <th>Service</th>
                                <th>Status</th>
                                <th>Created</th>
                                <th>Price</th>
                            </tr>
                        </thead>
                        <tbody>
                </HeaderTemplate>

                <ItemTemplate>
                    <tr>
                        <td><%# Eval("Ref") %></td>
                        <td><%# Eval("CustomerName") %></td>
                        <td><%# Eval("ServiceName") %></td>
                        <td><%# Eval("StatusHtml") %></td>
                        <td><%# Eval("CreatedAtText") %></td>
                        <td><%# Eval("PriceText") %></td>
                    </tr>
                </ItemTemplate>

                <FooterTemplate>
                        </tbody>
                    </table>
                </FooterTemplate>
            </asp:Repeater>

            <asp:Panel ID="pnlNoLatest" runat="server" Visible="false" CssClass="muted" style="padding:10px 0">
                No requests yet.
            </asp:Panel>
        </div>

    </div>

 
    <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.1/dist/chart.umd.min.js"></script>

    <script>

        (function () {
            const els = document.querySelectorAll('.js-reveal');
            const io = new IntersectionObserver((entries) => {
                entries.forEach(e => {
                    if (e.isIntersecting) { e.target.classList.add('show'); io.unobserve(e.target); }
                });
            }, { threshold: .15 });
            els.forEach(el => io.observe(el));
        })();


        (function () {
            const data = window.__dashData || { pending: 0, accepted: 0, completed: 0 };
            const ctx = document.getElementById('reqChart');
            if (!ctx) return;

            new Chart(ctx, {
                type: 'doughnut',
                data: {
                    labels: ['Pending', 'Accepted', 'Completed'],
                    datasets: [{
                        data: [data.pending, data.accepted, data.completed],
                        borderWidth: 1
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    plugins: { legend: { position: 'bottom' } }
                }
            });
        })();
    </script>
</asp:Content>
