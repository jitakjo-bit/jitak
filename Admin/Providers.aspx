<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Providers.aspx.cs" MasterPageFile="AdminMaster.Master" Inherits="WebApplication1.Admin.Providers" %>

 
<asp:Content ID="HeadC" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
        .prov-grid{
            display:grid;
            grid-template-columns: repeat(3, minmax(320px, 1fr));
            gap: 16px;
            align-items:start;
        }
        @media (max-width: 1200px){ .prov-grid{ grid-template-columns: repeat(2, minmax(320px, 1fr)); } }
        @media (max-width: 820px){ .prov-grid{ grid-template-columns: 1fr; } }

        .page-title{ color: rgba(255,255,255,.96) !important; }
        .page-subtitle{ color: rgba(255,255,255,.72) !important; }
        .eyebrow{ color: rgba(255,255,255,.55) !important; letter-spacing:.18em; }

        .page-head{ display:flex; align-items:flex-start; justify-content:space-between; gap:14px; flex-wrap:wrap; }
        .title-row{ display:flex; align-items:center; gap:10px; }
        .count-badge{
            display:inline-flex; align-items:center; gap:8px;
            padding: 8px 12px; border-radius: 999px;
            border: 1px solid rgba(255,255,255,.14);
            background: rgba(0,0,0,.18);
            color: rgba(255,255,255,.86);
            font-size: 12px;
        }

        .toolbar{ display:flex; gap:10px; flex-wrap:wrap; align-items:center; justify-content:space-between; margin-top:10px; }
        .tool-left{ display:flex; gap:10px; flex-wrap:wrap; align-items:center; }
        .tool-right{ display:flex; gap:10px; flex-wrap:wrap; align-items:center; }

        .input-glass{
            background: rgba(0,0,0,.14);
            border: 1px solid rgba(255,255,255,.12);
            color: rgba(255,255,255,.9);
            border-radius: 14px;
            padding: 10px 12px;
            outline:none;
        }
        .input-glass:focus{ border-color: rgba(96,165,250,.35); box-shadow: 0 0 0 4px rgba(96,165,250,.10); }

        .prov-card{
            border-radius: 22px;
            border: 1px solid rgba(255,255,255,.14);
            background: linear-gradient(180deg, rgba(255,255,255,.10), rgba(255,255,255,.06));
            box-shadow: 0 18px 60px rgba(0,0,0,.25);
            overflow:hidden;
            transition: transform .18s ease, box-shadow .18s ease, border-color .18s ease;
        }
        .prov-card:hover{
            transform: translateY(-5px);
            box-shadow: 0 26px 78px rgba(0,0,0,.34);
            border-color: rgba(96,165,250,.22);
        }

        .prov-head{
            padding: 14px 14px 10px 14px;
            display:flex; align-items:flex-start; justify-content:space-between; gap:12px;
            border-bottom: 1px solid rgba(255,255,255,.10);
        }
        .avatar{
            width:42px; height:42px; border-radius: 14px;
            display:flex; align-items:center; justify-content:center;
            background: rgba(99,102,241,.22);
            border: 1px solid rgba(99,102,241,.25);
            color: rgba(255,255,255,.92);
            font-weight: 900;
        }
        .prov-name{ font-weight: 850; font-size: 16px; color: rgba(255,255,255,.95); line-height:1.15; }
        .prov-sub{ color: rgba(255,255,255,.65); font-size: 12px; margin-top: 2px; }

        .badge-soft{
            padding: 6px 10px;
            border-radius: 999px;
            border: 1px solid rgba(255,255,255,.16);
            background: rgba(0,0,0,.20);
            color: rgba(255,255,255,.9);
            font-size: 12px;
            white-space:nowrap;
        }
        .b-pending{ border-color: rgba(250,204,21,.35); background: rgba(250,204,21,.14); }
        .b-approved{ border-color: rgba(34,197,94,.35); background: rgba(34,197,94,.14); }
        .b-rejected{ border-color: rgba(239,68,68,.35); background: rgba(239,68,68,.14); }

        .prov-body{ padding: 12px 14px; }
        .prov-row{ display:flex; gap:10px; flex-wrap:wrap; color: rgba(255,255,255,.70); font-size: 13px; }
        .prov-row i{ opacity:.85; }
        .prov-meta{ display:flex; justify-content:space-between; align-items:center; margin-top:10px; color: rgba(255,255,255,.60); font-size:12px; }

        .prov-actions{ display:flex; gap:8px; margin-top: 12px; }
        .btn-pill{ border-radius: 14px !important; }

        /* small animation */
        @keyframes fadeUp{ from{ opacity:0; transform: translateY(10px);} to{ opacity:1; transform: translateY(0);} }
        .fade-up{ animation: fadeUp .55s ease both; }

        /* Modal (glass) */
        .modal-content{
            border-radius: 22px;
            border: 1px solid rgba(255,255,255,.14);
            background: rgba(11,18,32,.88);
            backdrop-filter: blur(14px);
        }
        .modal-header{ border-bottom-color: rgba(255,255,255,.10); }
        .modal-footer{ border-top-color: rgba(255,255,255,.10); }
        .form-label{ color: rgba(255,255,255,.8); }
        .form-control{
            border-radius: 14px !important;
            background: rgba(0,0,0,.18) !important;
            border: 1px solid rgba(255,255,255,.12) !important;
            color: rgba(255,255,255,.9) !important;
        }
        .form-control::placeholder{ color: rgba(255,255,255,.45); }
    </style>
</asp:Content>

<asp:Content ID="MainC" ContentPlaceHolderID="MainContent" runat="server">

    <div class="page-head reveal">
        <div>
            <div class="eyebrow">APPROVALS</div>
            <div class="title-row">
                <h1 class="page-title mb-0">Providers</h1>
                <span class="count-badge">
                    <i class="fa-solid fa-user-check"></i>
                    <asp:Literal ID="litTotal" runat="server" Text="0 total" />
                </span>
            </div>
            <div class="page-subtitle">Approve or reject provider accounts before they appear to customers.</div>
        </div>
    </div>

    <asp:PlaceHolder ID="phAlert" runat="server" Visible="false">
        <div class="mt-3 reveal">
            <asp:Literal ID="litAlert" runat="server" />
        </div>
    </asp:PlaceHolder>

    <div class="toolbar reveal">
        <div class="tool-left">
            <asp:TextBox ID="txtSearch" runat="server" CssClass="input-glass" Width="280" placeholder="Search name / email / phone..." />

            <asp:DropDownList ID="ddlStatus" runat="server" CssClass="input-glass">
                <asp:ListItem Text="All" Value="All" Selected="True" />
                <asp:ListItem Text="Pending" Value="Pending" />
                <asp:ListItem Text="Approved" Value="Approved" />
                <asp:ListItem Text="Rejected" Value="Rejected" />
            </asp:DropDownList>

            <asp:LinkButton ID="btnFilter" runat="server" CssClass="btn btn-outline-light btn-pill"
                OnClick="btnFilter_Click" CausesValidation="false">
                <i class="fa-solid fa-filter me-2"></i>Filter
            </asp:LinkButton>

            <asp:LinkButton ID="btnReset" runat="server" CssClass="btn btn-outline-light btn-pill"
                OnClick="btnReset_Click" CausesValidation="false">
                <i class="fa-solid fa-rotate-left me-2"></i>Reset
            </asp:LinkButton>
        </div>

        <div class="tool-right">
            <span class="badge-soft b-pending"><i class="fa-regular fa-hourglass me-1"></i>Pending review</span>
        </div>
    </div>

    <div class="mt-3 prov-grid">
        <asp:Repeater ID="rptProviders" runat="server" OnItemCommand="rptProviders_ItemCommand">
            <ItemTemplate>
                <div class="prov-card prov-anim">
                    <div class="prov-head">
                        <div class="d-flex gap-3">
                            <div class="avatar"><%# GetInitial(Eval("FullName")) %></div>
                            <div>
                                <div class="prov-name"><%# Eval("FullName") %></div>
                                <div class="prov-sub"><%# Eval("Email") %></div>
                                <div class="prov-sub"><%# Eval("Phone") %></div>
                            </div>
                        </div>

                        <span class='badge-soft <%# StatusBadgeClass(Eval("Status")) %>'>
                            <%# Eval("Status") %>
                        </span>
                    </div>

                    <div class="prov-body">
                        <div class="prov-row">
                            <span><i class="fa-solid fa-store me-1"></i><%# Eval("BusinessName") %></span>
                            <span><i class="fa-solid fa-location-dot me-1"></i><%# Eval("City") %></span>
                        </div>

                        <div class="prov-meta">
                            <span><i class="fa-regular fa-calendar me-1"></i>Requested: <%# FormatDate(Eval("RequestedAt")) %></span>
                            <span>ID: <%# ShortId(Eval("ProviderUserId")) %></span>
                        </div>

                        <asp:PlaceHolder ID="phPending" runat="server"
                            Visible='<%# string.Equals((Eval("Status")+"").Trim(), "Pending", StringComparison.OrdinalIgnoreCase) %>'>
                            <div class="prov-actions">
                                <asp:LinkButton ID="btnApprove" runat="server"
                                    CssClass="btn btn-success btn-sm btn-pill"
                                    CommandName="Approve"
                                    CommandArgument='<%# Eval("ProviderUserId") %>'
                                    OnClientClick="return confirm('Approve this provider?');"
                                    CausesValidation="false">
                                    <i class="fa-solid fa-circle-check me-1"></i> Approve
                                </asp:LinkButton>

                                <asp:LinkButton ID="btnRejectOpen" runat="server"
                                    CssClass="btn btn-outline-danger btn-sm btn-pill"
                                    CommandName="RejectOpen"
                                    CommandArgument='<%# Eval("ProviderUserId") %>'
                                    CausesValidation="false">
                                    <i class="fa-solid fa-circle-xmark me-1"></i> Reject
                                </asp:LinkButton>
                            </div>
                        </asp:PlaceHolder>

                        <asp:PlaceHolder ID="phReviewed" runat="server"
                            Visible='<%# !string.Equals((Eval("Status")+"").Trim(), "Pending", StringComparison.OrdinalIgnoreCase) %>'>
                            <div class="prov-actions">
                                <asp:LinkButton ID="btnBackToPending" runat="server"
                                    CssClass="btn btn-outline-light btn-sm btn-pill"
                                    CommandName="BackToPending"
                                    CommandArgument='<%# Eval("ProviderUserId") %>'
                                    OnClientClick="return confirm('Move back to Pending?');"
                                    CausesValidation="false">
                                    <i class="fa-solid fa-rotate-left me-1"></i> Back to Pending
                                </asp:LinkButton>
                            </div>
                        </asp:PlaceHolder>

                    </div>
                </div>
            </ItemTemplate>
        </asp:Repeater>
    </div>

    <asp:Panel ID="pnlEmpty" runat="server" Visible="false" CssClass="card-glass reveal mt-3">
        <div class="card-body">
            <div class="empty-state">
                <i class="fa-regular fa-folder-open"></i>
                <div class="fw-semibold mt-2">No providers found</div>
                <div class="text-muted2 small">Try changing filter or search.</div>
            </div>
        </div>
    </asp:Panel>

    <!-- REJECT MODAL -->
    <div class="modal fade" id="rejectModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content">

                <div class="modal-header">
                    <h5 class="modal-title">Reject Provider</h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>

                <div class="modal-body">
                    <asp:HiddenField ID="hfRejectId" runat="server" Value="" />

                    <label class="form-label">Reason / Notes</label>
                    <asp:TextBox ID="txtRejectNotes" runat="server" TextMode="MultiLine" Rows="4"
                        CssClass="form-control" placeholder="Write the reason for rejection..." />

                    <asp:RequiredFieldValidator ID="rfvRejectNotes" runat="server"
                        ControlToValidate="txtRejectNotes"
                        ErrorMessage="Rejection notes are required."
                        ForeColor="#ffb4b4" Display="Dynamic"
                        ValidationGroup="Rej" />
                </div>

                <div class="modal-footer">
                    <asp:LinkButton ID="btnConfirmReject" runat="server"
                        CssClass="btn btn-danger btn-pill"
                        OnClick="btnConfirmReject_Click"
                        ValidationGroup="Rej"
                        CausesValidation="true">
                        <i class="fa-solid fa-ban me-2"></i>Reject
                    </asp:LinkButton>

                    <button type="button" class="btn btn-outline-light btn-pill" data-bs-dismiss="modal">
                        Cancel
                    </button>
                </div>

            </div>
        </div>
    </div>

    <script>
        // small stagger animation
        (function () {
            var cards = document.querySelectorAll(".prov-anim");
            cards.forEach(function (c, i) {
                c.classList.add("fade-up");
                c.style.animationDelay = (i * 60) + "ms";
            });
        })();
    </script>

</asp:Content>
