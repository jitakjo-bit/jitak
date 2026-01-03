<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Users.aspx.cs" MasterPageFile="~/Admin/AdminMaster.Master"  Inherits="WebApplication1.Admin.Users" %>

 
<asp:Content ID="HeadC" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
        .usr-grid{
            display:grid;
            grid-template-columns: repeat(3, minmax(320px, 1fr));
            gap: 16px;
            align-items:start;
        }
        @media (max-width: 1200px){ .usr-grid{ grid-template-columns: repeat(2, minmax(320px, 1fr)); } }
        @media (max-width: 820px){ .usr-grid{ grid-template-columns: 1fr; } }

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

        .usr-card{
            border-radius: 22px;
            border: 1px solid rgba(255,255,255,.14);
            background: linear-gradient(180deg, rgba(255,255,255,.10), rgba(255,255,255,.06));
            box-shadow: 0 18px 60px rgba(0,0,0,.25);
            overflow:hidden;
            transition: transform .18s ease, box-shadow .18s ease, border-color .18s ease;
        }
        .usr-card:hover{
            transform: translateY(-5px);
            box-shadow: 0 26px 78px rgba(0,0,0,.34);
            border-color: rgba(96,165,250,.22);
        }

        .usr-head{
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
        .usr-name{ font-weight: 850; font-size: 16px; color: rgba(255,255,255,.95); line-height:1.15; }
        .usr-sub{ color: rgba(255,255,255,.65); font-size: 12px; margin-top: 2px; }

        .badge-soft{
            padding: 6px 10px;
            border-radius: 999px;
            border: 1px solid rgba(255,255,255,.16);
            background: rgba(0,0,0,.20);
            color: rgba(255,255,255,.9);
            font-size: 12px;
            white-space:nowrap;
        }
        .b-admin{ border-color: rgba(244,114,182,.35); background: rgba(244,114,182,.14); }
        .b-provider{ border-color: rgba(96,165,250,.35); background: rgba(96,165,250,.14); }
        .b-customer{ border-color: rgba(34,197,94,.35); background: rgba(34,197,94,.14); }

        .b-active{ border-color: rgba(34,197,94,.35); background: rgba(34,197,94,.14); }
        .b-inactive{ border-color: rgba(239,68,68,.35); background: rgba(239,68,68,.14); }

        .b-pending{ border-color: rgba(250,204,21,.35); background: rgba(250,204,21,.14); }
        .b-approved{ border-color: rgba(34,197,94,.35); background: rgba(34,197,94,.14); }
        .b-rejected{ border-color: rgba(239,68,68,.35); background: rgba(239,68,68,.14); }

        .usr-body{ padding: 12px 14px; }
        .usr-row{ display:flex; gap:10px; flex-wrap:wrap; color: rgba(255,255,255,.70); font-size: 13px; }
        .usr-meta{ display:flex; justify-content:space-between; align-items:center; margin-top:10px; color: rgba(255,255,255,.60); font-size:12px; }
        .usr-actions{ display:flex; gap:8px; margin-top: 12px; flex-wrap:wrap; }
        .btn-pill{ border-radius: 14px !important; }

        @keyframes fadeUp{ from{ opacity:0; transform: translateY(10px);} to{ opacity:1; transform: translateY(0);} }
        .fade-up{ animation: fadeUp .55s ease both; }

        /* Modal glass */
        .modal-content{
            border-radius: 22px;
            border: 1px solid rgba(255,255,255,.14);
            background: rgba(11,18,32,.88);
            backdrop-filter: blur(14px);
        }
        .modal-header{ border-bottom-color: rgba(255,255,255,.10); }
        .modal-footer{ border-top-color: rgba(255,255,255,.10); }
        .form-label{ color: rgba(255,255,255,.8); }
        .form-control, .form-select{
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
            <div class="eyebrow">MANAGE</div>
            <div class="title-row">
                <h1 class="page-title mb-0">Users</h1>
                <span class="count-badge">
                    <i class="fa-solid fa-users"></i>
                    <asp:Literal ID="litTotalUsers" runat="server" Text="0 total" />
                </span>
            </div>
            <div class="page-subtitle">Manage accounts, roles, activation, and reset passwords.</div>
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

            <asp:DropDownList ID="ddlRole" runat="server" CssClass="input-glass">
                <asp:ListItem Text="All roles" Value="All" Selected="True" />
                <asp:ListItem Text="Admin" Value="Admin" />
                <asp:ListItem Text="Provider" Value="Provider" />
                <asp:ListItem Text="Customer" Value="Customer" />
            </asp:DropDownList>

            <asp:DropDownList ID="ddlStatus" runat="server" CssClass="input-glass">
                <asp:ListItem Text="All" Value="All" Selected="True" />
                <asp:ListItem Text="Active" Value="Active" />
                <asp:ListItem Text="Inactive" Value="Inactive" />
            </asp:DropDownList>

            <asp:DropDownList ID="ddlProviderStatus" runat="server" CssClass="input-glass">
                <asp:ListItem Text="Provider status (All)" Value="All" Selected="True" />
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
            <asp:LinkButton ID="btnAddUser" runat="server" CssClass="btn btn-primary btn-soft btn-pill"
                OnClick="btnAddUser_Click" CausesValidation="false">
                <i class="fa-solid fa-user-plus me-2"></i> Add User
            </asp:LinkButton>
        </div>
    </div>

    <div class="mt-3 usr-grid">
        <asp:Repeater ID="rptUsers" runat="server" OnItemCommand="rptUsers_ItemCommand">
            <ItemTemplate>
                <div class="usr-card usr-anim">
                    <div class="usr-head">
                        <div class="d-flex gap-3">
                            <div class="avatar"><%# GetInitial(Eval("FullName")) %></div>
                            <div>
                                <div class="usr-name"><%# Eval("FullName") %></div>
                                <div class="usr-sub"><%# Eval("Email") %></div>
                                <div class="usr-sub"><%# Eval("Phone") %></div>
                            </div>
                        </div>

                        <div class="d-flex flex-column gap-2 align-items-end">
                            <span class='badge-soft <%# RoleBadgeClass(Eval("Role")) %>'><%# Eval("Role") %></span>
                            <span class='badge-soft <%# ActiveBadgeClass(Eval("IsActive")) %>'>
                                <%# Convert.ToBoolean(Eval("IsActive")) ? "Active" : "Inactive" %>
                            </span>

                            <asp:PlaceHolder runat="server"
                                Visible='<%# string.Equals((Eval("Role")+"").Trim(), "Provider", StringComparison.OrdinalIgnoreCase) %>'>
                                <span class='badge-soft <%# ProviderStatusBadgeClass(Eval("ProviderStatus")) %>'>
                                    <%# (Eval("ProviderStatus")==DBNull.Value || Eval("ProviderStatus")==null) ? "Pending" : Eval("ProviderStatus") %>
                                </span>
                            </asp:PlaceHolder>
                        </div>
                    </div>

                    <div class="usr-body">
                        <div class="usr-row">
                            <span><i class="fa-regular fa-calendar me-1"></i>Created: <%# FormatDate(Eval("CreatedAt")) %></span>
                        </div>

                        <div class="usr-meta">
                            <span>ID: <%# ShortId(Eval("UserId")) %></span>

                            <asp:PlaceHolder runat="server"
                                Visible='<%# string.Equals((Eval("Role")+"").Trim(), "Provider", StringComparison.OrdinalIgnoreCase) %>'>
                                <span class="small">
                                    <a class="text-decoration-none" href='<%# ResolveUrl("~/Admin/Providers.aspx") %>'>
                                        <i class="fa-solid fa-user-check me-1"></i>Approvals
                                    </a>
                                </span>
                            </asp:PlaceHolder>
                        </div>

                        <div class="usr-actions">
                            <asp:LinkButton ID="btnEdit" runat="server"
                                CssClass="btn btn-outline-light btn-sm btn-pill"
                                CommandName="EditUser"
                                CommandArgument='<%# Eval("UserId") %>'
                                CausesValidation="false">
                                <i class="fa-solid fa-pen-to-square me-1"></i>Edit
                            </asp:LinkButton>

                            

                            <asp:LinkButton ID="btnResetPwd" runat="server"
                                CssClass="btn btn-outline-danger btn-sm btn-pill"
                                CommandName="ResetPwdOpen"
                                CommandArgument='<%# Eval("UserId") %>'
                                CausesValidation="false">
                                <i class="fa-solid fa-key me-1"></i>Reset Password
                            </asp:LinkButton>
                        </div>
                    </div>
                </div>
            </ItemTemplate>
        </asp:Repeater>
    </div>

    <asp:Panel ID="pnlEmpty" runat="server" Visible="false" CssClass="card-glass reveal mt-3">
        <div class="card-body">
            <div class="empty-state">
                <i class="fa-regular fa-folder-open"></i>
                <div class="fw-semibold mt-2">No users found</div>
                <div class="text-muted2 small">Try changing filter or search.</div>
            </div>
        </div>
    </asp:Panel>

    <!-- USER MODAL (Add/Edit) -->
    <div class="modal fade" id="userModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-lg modal-dialog-centered">
            <div class="modal-content">

                <div class="modal-header">
                    <h5 class="modal-title">
                        <asp:Literal ID="litUserModalTitle" runat="server" Text="Add User" />
                    </h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>

                <div class="modal-body">
                    <asp:HiddenField ID="hfUserId" runat="server" Value="" />

                    <div class="row g-3">
                        <div class="col-md-6">
                            <label class="form-label">Full name</label>
                            <asp:TextBox ID="txtFullName" runat="server" CssClass="form-control" placeholder="Full name" />
                            <asp:RequiredFieldValidator ID="rfvFullName" runat="server"
                                ControlToValidate="txtFullName"
                                ErrorMessage="Full name is required."
                                ForeColor="#ffb4b4" Display="Dynamic"
                                ValidationGroup="User" />
                        </div>

                        <div class="col-md-6">
                            <label class="form-label">Email</label>
                            <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control" placeholder="email@example.com" />
                            <asp:RequiredFieldValidator ID="rfvEmail" runat="server"
                                ControlToValidate="txtEmail"
                                ErrorMessage="Email is required."
                                ForeColor="#ffb4b4" Display="Dynamic"
                                ValidationGroup="User" />
                        </div>

                        <div class="col-md-6">
                            <label class="form-label">Phone (optional)</label>
                            <asp:TextBox ID="txtPhone" runat="server" CssClass="form-control" placeholder="+962..." />
                        </div>

                        <div class="col-md-3">
                            <label class="form-label">Role</label>
                            <asp:DropDownList ID="ddlEditRole" runat="server" CssClass="form-select">
                                <asp:ListItem Text="Admin" Value="Admin" />
                                <asp:ListItem Text="Provider" Value="Provider" />
                                <asp:ListItem Text="Customer" Value="Customer" Selected="True" />
                            </asp:DropDownList>
                        </div>

                        <div class="col-md-3 d-flex align-items-end">
                            <div class="form-check">
                                <asp:CheckBox ID="chkEditActive" runat="server" CssClass="form-check-input" Checked="true" />
                                <label class="form-check-label">Active</label>
                            </div>
                        </div>

                        <asp:PlaceHolder ID="phCreatePassword" runat="server" Visible="true">
                            <div class="col-md-6">
                                <label class="form-label">Password</label>
                                <asp:TextBox ID="txtNewPassword" runat="server" CssClass="form-control" TextMode="Password" />
                                <asp:RequiredFieldValidator ID="rfvPwd" runat="server"
                                    ControlToValidate="txtNewPassword"
                                    ErrorMessage="Password is required."
                                    ForeColor="#ffb4b4" Display="Dynamic"
                                    ValidationGroup="User" />
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">Confirm password</label>
                                <asp:TextBox ID="txtConfirmPassword" runat="server" CssClass="form-control" TextMode="Password" />
                                <asp:CompareValidator ID="cvPwd" runat="server"
                                    ControlToCompare="txtNewPassword" ControlToValidate="txtConfirmPassword"
                                    ErrorMessage="Passwords do not match."
                                    ForeColor="#ffb4b4" Display="Dynamic"
                                    ValidationGroup="User" />
                            </div>
                        </asp:PlaceHolder>
                    </div>
                </div>

                <div class="modal-footer">
                    <asp:LinkButton ID="btnSaveUser" runat="server"
                        CssClass="btn btn-primary btn-soft btn-pill"
                        OnClick="btnSaveUser_Click"
                        ValidationGroup="User"
                        CausesValidation="true">
                        <i class="fa-solid fa-floppy-disk me-2"></i>Save
                    </asp:LinkButton>

                    <button type="button" class="btn btn-outline-light btn-pill" data-bs-dismiss="modal">Cancel</button>
                </div>

            </div>
        </div>
    </div>

    <!-- RESET PASSWORD MODAL -->
    <div class="modal fade" id="pwdModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content">

                <div class="modal-header">
                    <h5 class="modal-title">Reset Password</h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>

                <div class="modal-body">
                    <asp:HiddenField ID="hfPwdUserId" runat="server" Value="" />

                    <label class="form-label">New password</label>
                    <asp:TextBox ID="txtPwd1" runat="server" CssClass="form-control" TextMode="Password" />

                    <asp:RequiredFieldValidator ID="rfvPwd1" runat="server"
                        ControlToValidate="txtPwd1"
                        ErrorMessage="Password is required."
                        ForeColor="#ffb4b4" Display="Dynamic"
                        ValidationGroup="Pwd" />

                    <div class="mt-3"></div>

                    <label class="form-label">Confirm password</label>
                    <asp:TextBox ID="txtPwd2" runat="server" CssClass="form-control" TextMode="Password" />

                    <asp:CompareValidator ID="cvPwd2" runat="server"
                        ControlToCompare="txtPwd1" ControlToValidate="txtPwd2"
                        ErrorMessage="Passwords do not match."
                        ForeColor="#ffb4b4" Display="Dynamic"
                        ValidationGroup="Pwd" />
                </div>

                <div class="modal-footer">
                    <asp:LinkButton ID="btnConfirmResetPwd" runat="server"
                        CssClass="btn btn-danger btn-pill"
                        OnClick="btnConfirmResetPwd_Click"
                        ValidationGroup="Pwd"
                        CausesValidation="true">
                        <i class="fa-solid fa-key me-2"></i>Reset
                    </asp:LinkButton>

                    <button type="button" class="btn btn-outline-light btn-pill" data-bs-dismiss="modal">Cancel</button>
                </div>

            </div>
        </div>
    </div>

    <script>
        // stagger animation for cards
        (function () {
            var cards = document.querySelectorAll(".usr-anim");
            cards.forEach(function (c, i) {
                c.classList.add("fade-up");
                c.style.animationDelay = (i * 60) + "ms";
            });
        })();
    </script>

</asp:Content>
