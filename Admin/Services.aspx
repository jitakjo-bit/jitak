<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Services.aspx.cs" MasterPageFile="AdminMaster.Master"  Inherits="WebApplication1.Admin.Services" %>

<asp:Content ID="HeadC" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
        .svc-grid{
            display:grid;
            grid-template-columns: repeat(3, minmax(320px, 1fr));
            gap: 16px;
            align-items:start;
        }
        @media (max-width: 1200px){ .svc-grid{ grid-template-columns: repeat(2, minmax(320px, 1fr)); } }
        @media (max-width: 820px){ .svc-grid{ grid-template-columns: 1fr; } }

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

        .svc-card{
            border-radius: 22px;
            border: 1px solid rgba(255,255,255,.14);
            background: linear-gradient(180deg, rgba(255,255,255,.10), rgba(255,255,255,.06));
            box-shadow: 0 18px 60px rgba(0,0,0,.25);
            overflow:hidden;
            transition: transform .18s ease, box-shadow .18s ease, border-color .18s ease;
        }
        .svc-card:hover{
            transform: translateY(-5px);
            box-shadow: 0 26px 78px rgba(0,0,0,.34);
            border-color: rgba(96,165,250,.22);
        }

        .svc-thumb{
            height: 120px;
            background: rgba(0,0,0,.18);
            border-bottom: 1px solid rgba(255,255,255,.12);
            position: relative;
        }
        .svc-thumb img{ width:100%; height:100%; object-fit:cover; display:block; filter:saturate(1.12) contrast(1.02); }
        .svc-badges{ position:absolute; left:12px; bottom:12px; display:flex; gap:8px; flex-wrap:wrap; }

        .badge-soft{
            padding: 6px 10px;
            border-radius: 999px;
            border: 1px solid rgba(255,255,255,.16);
            background: rgba(0,0,0,.20);
            color: rgba(255,255,255,.9);
            font-size: 12px;
        }
        .badge-on{ border-color: rgba(34,197,94,.35); background: rgba(34,197,94,.14); }
        .badge-off{ border-color: rgba(239,68,68,.35); background: rgba(239,68,68,.14); }

        .svc-body{ padding: 12px 14px; }
        .svc-title{ font-weight: 850; font-size: 18px; color: rgba(255,255,255,.95); margin-bottom: 6px; }
        .svc-desc{ color: rgba(255,255,255,.70); font-size: 13px; line-height:1.45; min-height:38px; }
        .svc-meta{ display:flex; justify-content:space-between; align-items:center; margin-top:10px; color: rgba(255,255,255,.60); font-size:12px; }
        .svc-actions{ display:flex; gap: 8px; margin-top: 12px; }
        .btn-pill{ border-radius: 14px !important; }

        /* Modal */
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
                <h1 class="page-title mb-0">Services</h1>
                <span class="count-badge">
                    <i class="fa-solid fa-screwdriver-wrench"></i>
                    <asp:Literal ID="litTotalServices" runat="server" Text="0 total" />
                </span>
            </div>
            <div class="page-subtitle">Create services under categories (repair, selling, installation, etc.).</div>
        </div>
    </div>

    <asp:PlaceHolder ID="phAlert" runat="server" Visible="false">
        <div class="mt-3 reveal">
            <asp:Literal ID="litAlert" runat="server" />
        </div>
    </asp:PlaceHolder>

    <div class="toolbar reveal">
        <div class="tool-left">
            <asp:TextBox ID="txtSearch" runat="server" CssClass="input-glass" Width="260" placeholder="Search services..." />

            <asp:DropDownList ID="ddlCategoryFilter" runat="server" CssClass="input-glass" />

            <asp:DropDownList ID="ddlStatus" runat="server" CssClass="input-glass">
                <asp:ListItem Text="All" Value="All" Selected="True" />
                <asp:ListItem Text="Active" Value="Active" />
                <asp:ListItem Text="Inactive" Value="Inactive" />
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
            <asp:LinkButton ID="btnAddNew" runat="server" CssClass="btn btn-primary btn-soft btn-pill"
                OnClick="btnAddNew_Click" CausesValidation="false">
                <i class="fa-solid fa-plus me-2"></i> Add Service
            </asp:LinkButton>
        </div>
    </div>

    <div class="mt-3 svc-grid reveal">
        <asp:Repeater ID="rptServices" runat="server" OnItemCommand="rptServices_ItemCommand">
            <ItemTemplate>
                <div class="svc-card">
                    <div class="svc-thumb">
                        <img src='<%# GetImageUrl(Eval("ImagePath")) %>' alt="Service" />
                        <div class="svc-badges">
                            <span class="badge-soft"><i class="fa-solid fa-folder-tree me-1"></i><%# Eval("CategoryName") %></span>
                            <span class='badge-soft <%# (Convert.ToBoolean(Eval("IsActive")) ? "badge-on" : "badge-off") %>'>
                                <%# (Convert.ToBoolean(Eval("IsActive")) ? "Active" : "Inactive") %>
                            </span>
                            <span class="badge-soft"><i class="fa-solid fa-arrow-up-wide-short me-1"></i>Sort: <%# Eval("SortOrder") %></span>
                        </div>
                    </div>

                    <div class="svc-body">
                        <div class="svc-title"><%# Eval("Name") %></div>
                        <div class="svc-desc"><%# Eval("Description") %></div>

                        <div class="svc-meta">
                            <span>
                                <i class="fa-regular fa-clock me-1"></i>
                                <%# Eval("DurationMinutes") == DBNull.Value ? "-" : (Eval("DurationMinutes") + " mins") %>
                            </span>

                            <span>
                                <i class="fa-solid fa-tag me-1"></i>
                                <%# Eval("StartingPrice") == DBNull.Value ? "-" : ("JD" + string.Format("{0:0.00}", Eval("StartingPrice"))) %>
                            </span>
                        </div>

                        <div class="svc-actions">
                            <asp:LinkButton ID="btnEdit" runat="server" CssClass="btn btn-outline-light btn-sm btn-pill"
                                CommandName="EditSvc" CommandArgument='<%# Eval("ServiceId") %>' CausesValidation="false">
                                <i class="fa-solid fa-pen-to-square me-1"></i> Edit
                            </asp:LinkButton>

                            <asp:LinkButton ID="btnDelete" runat="server" CssClass="btn btn-outline-danger btn-sm btn-pill"
                                CommandName="DeleteSvc" CommandArgument='<%# Eval("ServiceId") %>'
                                OnClientClick="return confirm('Delete this service?');" CausesValidation="false">
                                <i class="fa-solid fa-trash me-1"></i> Delete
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
                <div class="fw-semibold mt-2">No services yet</div>
                <div class="text-muted2 small">Click “Add Service” to create your first service.</div>
            </div>
        </div>
    </asp:Panel>

 
    <div class="modal fade" id="svcModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-lg modal-dialog-centered">
            <div class="modal-content">

                <div class="modal-header">
                    <h5 class="modal-title">
                        <asp:Literal ID="litModalTitle" runat="server" Text="Add Service" />
                    </h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>

                <div class="modal-body">
                    <asp:HiddenField ID="hfServiceId" runat="server" Value="0" />
                    <asp:HiddenField ID="hfExistingImage" runat="server" Value="" />

                    <div class="row g-3">
                        <div class="col-md-6">
                            <label class="form-label">Category</label>
                            <asp:DropDownList ID="ddlCategory" runat="server" CssClass="form-select" />
                            <asp:RequiredFieldValidator ID="rfvCat" runat="server"
                                ControlToValidate="ddlCategory" InitialValue="0"
                                ErrorMessage="Category is required."
                                ForeColor="#ffb4b4" Display="Dynamic"
                                ValidationGroup="Svc" />
                        </div>

                        <div class="col-md-6">
                            <label class="form-label">Service name</label>
                            <asp:TextBox ID="txtName" runat="server" CssClass="form-control" placeholder="e.g. Lighting repair" />
                            <asp:RequiredFieldValidator ID="rfvName" runat="server"
                                ControlToValidate="txtName"
                                ErrorMessage="Name is required."
                                ForeColor="#ffb4b4" Display="Dynamic"
                                ValidationGroup="Svc" />
                        </div>

                        <div class="col-12">
                            <label class="form-label">Description</label>
                            <asp:TextBox ID="txtDescription" runat="server" TextMode="MultiLine" Rows="4"
                                CssClass="form-control" placeholder="Short description..." />
                        </div>

                        <div class="col-md-4">
                            <label class="form-label">Starting price (optional)</label>
                            <asp:TextBox ID="txtPrice" runat="server" CssClass="form-control" placeholder="e.g. 10.00" />
                        </div>

                        <div class="col-md-4">
                            <label class="form-label">Duration minutes (optional)</label>
                            <asp:TextBox ID="txtDuration" runat="server" CssClass="form-control" placeholder="e.g. 45" />
                        </div>

                        <div class="col-md-4">
                            <label class="form-label">Sort order</label>
                            <asp:TextBox ID="txtSort" runat="server" CssClass="form-control" Text="0" />
                        </div>

                        <div class="col-md-3 d-flex align-items-end">
                            <div class="form-check">
                                <asp:CheckBox ID="chkActive" runat="server" CssClass="form-check-input" Checked="true" />
                                <label class="form-check-label">Active</label>
                            </div>
                        </div>

                        <div class="col-12">
                            <label class="form-label">Image (optional)</label>
                            <asp:FileUpload ID="fuImage" runat="server" CssClass="form-control" />
                            <div class="text-muted2 small mt-1">Allowed: .jpg .jpeg .png .webp (max 2MB)</div>
                        </div>
                    </div>
                </div>

                <div class="modal-footer">
                    <asp:LinkButton ID="btnSave" runat="server" CssClass="btn btn-primary btn-soft btn-pill"
                        OnClick="btnSave_Click" ValidationGroup="Svc" CausesValidation="true">
                        <i class="fa-solid fa-floppy-disk me-2"></i>Save
                    </asp:LinkButton>

                    <button type="button" class="btn btn-outline-light btn-pill" data-bs-dismiss="modal">
                        Cancel
                    </button>
                </div>

            </div>
        </div>
    </div>

</asp:Content>