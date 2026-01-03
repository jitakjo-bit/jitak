<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Categories.aspx.cs" MasterPageFile="AdminMaster.Master" Inherits="WebApplication1.Admin.Categories" %>

<asp:Content ID="HeadC" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
       .cat-grid{
  display: grid;
  grid-template-columns: repeat(3, minmax(320px, 1fr));
  gap: 16px;
  align-items: start;
}

@media (max-width: 1200px){
  .cat-grid{ grid-template-columns: repeat(2, minmax(320px, 1fr)); }
}
@media (max-width: 820px){
  .cat-grid{ grid-template-columns: 1fr; }
}

 
.page-title{ color: rgba(255,255,255,.96) !important; }
.page-subtitle{ color: rgba(255,255,255,.72) !important; }
.eyebrow{ color: rgba(255,255,255,.55) !important; letter-spacing:.18em; }

 
.page-head{
  display:flex;
  align-items:flex-start;
  justify-content:space-between;
  gap: 14px;
  flex-wrap: wrap;
}
.title-row{
  display:flex;
  align-items:center;
  gap: 10px;
}
.count-badge{
  display:inline-flex;
  align-items:center;
  gap: 8px;
  padding: 8px 12px;
  border-radius: 999px;
  border: 1px solid rgba(255,255,255,.14);
  background: rgba(0,0,0,.18);
  color: rgba(255,255,255,.86);
  font-size: 12px;
}

 
.cat-card{
  border-radius: 22px;
  border: 1px solid rgba(255,255,255,.14);
  background: linear-gradient(180deg, rgba(255,255,255,.10), rgba(255,255,255,.06));
  box-shadow: 0 18px 60px rgba(0,0,0,.25);
  overflow: hidden;
  transition: transform .18s ease, box-shadow .18s ease, border-color .18s ease;
}
.cat-card:hover{
  transform: translateY(-5px);
  box-shadow: 0 26px 78px rgba(0,0,0,.34);
  border-color: rgba(96,165,250,.22);
}

.cat-thumb{
  height: 120px;  
  background: rgba(0,0,0,.18);
  border-bottom: 1px solid rgba(255,255,255,.12);
  position: relative;
}
.cat-thumb img{
  width: 100%;
  height: 100%;
  object-fit: cover;
  display:block;
  filter: saturate(1.12) contrast(1.02);
}

 
.cat-thumb .cat-badges{
  position:absolute;
  left: 12px; bottom: 12px;
  display:flex; gap: 8px; flex-wrap: wrap;
}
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

 
.cat-body{ padding: 12px 14px; }
.cat-title{
  font-weight: 850;
  letter-spacing:-0.01em;
  margin-bottom: 6px;
  font-size: 18px;
  color: rgba(255,255,255,.95);
}
.cat-desc{
  color: rgba(255,255,255,.70);
  font-size: 13px;
  line-height: 1.45;
  min-height: 38px;  
}
.cat-meta{
  display:flex;
  justify-content:space-between;
  align-items:center;
  margin-top: 10px;
  color: rgba(255,255,255,.60);
  font-size: 12px;
}
.cat-actions{
  display:flex;
  gap: 8px;
  margin-top: 12px;
}
.btn-pill{ border-radius: 14px !important; }

    </style>
</asp:Content>

<asp:Content ID="MainC" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-head reveal">
    <div>
        <div class="eyebrow">MANAGE</div>

        <div class="title-row">
            <h1 class="page-title mb-0">Categories</h1>
            <span class="count-badge">
                <i class="fa-solid fa-layer-group"></i>
                <asp:Literal ID="litTotalCats" runat="server" Text="0 total" />
            </span>
        </div>

        <div class="page-subtitle">Create and organize service categories with images and ordering.</div>
    </div>
</div>

    <asp:PlaceHolder ID="phAlert" runat="server" Visible="false">
        <div class="alert mt-3 reveal" role="alert">
            <asp:Literal ID="litAlert" runat="server" />
        </div>
    </asp:PlaceHolder>

    <div class="toolbar reveal">
        <div class="tool-left">
            <asp:TextBox ID="txtSearch" runat="server" CssClass="input-glass" Width="280"
                placeholder="Search categories..." />

            <asp:DropDownList ID="ddlStatus" runat="server" CssClass="input-glass">
                <asp:ListItem Text="All" Value="All" Selected="True" />
                <asp:ListItem Text="Active" Value="Active" />
                <asp:ListItem Text="Inactive" Value="Inactive" />
            </asp:DropDownList>

           <asp:LinkButton ID="btnFilter" runat="server"
    CssClass="btn btn-outline-light btn-pill"
    OnClick="btnFilter_Click"
    CausesValidation="false">
    <i class="fa-solid fa-filter me-2"></i>Filter
</asp:LinkButton>

           <asp:LinkButton ID="btnClear" runat="server"
    CssClass="btn btn-outline-light btn-pill"
    OnClick="btnClear_Click"
    CausesValidation="false">
    <i class="fa-solid fa-rotate-left me-2"></i>Reset
</asp:LinkButton>
        </div>

        <div class="tool-right">
        <asp:LinkButton ID="btnAddNew" runat="server"
    CssClass="btn btn-primary btn-soft btn-pill"
    OnClick="btnAddNew_Click"
    CausesValidation="false">
    <i class="fa-solid fa-plus me-2"></i> Add Category
</asp:LinkButton>
        </div>
    </div>

    <div class="mt-3 cat-grid reveal">
        <asp:Repeater ID="rptCategories" runat="server" OnItemCommand="rptCategories_ItemCommand">
            <ItemTemplate>
                <div class="cat-card">
                    <div class="cat-thumb">
                        <img src='<%# GetImageUrl(Eval("ImagePath")) %>' alt="Category" />
                        <div class="cat-badges">
                            <span class='badge-soft <%# (Convert.ToBoolean(Eval("IsActive")) ? "badge-on" : "badge-off") %>'>
                                <%# (Convert.ToBoolean(Eval("IsActive")) ? "Active" : "Inactive") %>
                            </span>
                            <span class="badge-soft">
                                <i class="fa-solid fa-arrow-up-wide-short me-1"></i> Sort: <%# Eval("SortOrder") %>
                            </span>
                            <span class="badge-soft">
                                <i class="fa-solid fa-screwdriver-wrench me-1"></i> Services: <%# Eval("ServicesCount") %>
                            </span>
                        </div>
                    </div>

                    <div class="cat-body">
                        <div class="cat-title"><%# Eval("Name") %></div>
                        <div class="cat-desc"><%# Eval("Description") %></div>

                        <div class="cat-meta">
                            <span><i class="fa-regular fa-calendar me-1"></i><%# Eval("CreatedAt", "{0:yyyy-MM-dd}") %></span>
                            <span>ID: <%# Eval("CategoryId") %></span>
                        </div>

                        <div class="cat-actions">
                            <asp:LinkButton ID="btnEdit" runat="server" CssClass="btn btn-outline-light btn-sm btn-pill"
                                CommandName="EditCat" CommandArgument='<%# Eval("CategoryId") %>'>
                                <i class="fa-solid fa-pen-to-square me-1"></i> Edit
                            </asp:LinkButton>

                            <asp:LinkButton ID="btnDelete" runat="server" CssClass="btn btn-outline-danger btn-sm btn-pill"
                                CommandName="DeleteCat" CommandArgument='<%# Eval("CategoryId") %>'
                                OnClientClick="return confirm('Delete this category?');">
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
                <div class="fw-semibold mt-2">No categories yet</div>
                <div class="text-muted2 small">Click “Add Category” to create your first category.</div>
            </div>
        </div>
    </asp:Panel>

 
    <div class="modal fade" id="catModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-lg modal-dialog-centered">
            <div class="modal-content">

                <div class="modal-header">
                    <h5 class="modal-title">
                        <asp:Literal ID="litModalTitle" runat="server" Text="Add Category" />
                    </h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>

                <div class="modal-body">
                    <asp:HiddenField ID="hfCategoryId" runat="server" Value="0" />
                    <asp:HiddenField ID="hfExistingImage" runat="server" Value="" />

                    <div class="row g-3">
                        <div class="col-md-7">
                            <label class="form-label">Category name</label>
                            <asp:TextBox ID="txtName" runat="server" CssClass="form-control" placeholder="e.g. Electricity" />
                          <asp:RequiredFieldValidator ID="rfvName" runat="server" ControlToValidate="txtName"   ErrorMessage="Name is required."  ForeColor="#ffb4b4" Display="Dynamic"   ValidationGroup="Cat" />
                        </div>

                        <div class="col-md-3">
                            <label class="form-label">Sort order</label>
                            <asp:TextBox ID="txtSort" runat="server" CssClass="form-control" Text="0" />
                        </div>

                        <div class="col-md-2 d-flex align-items-end">
                            <div class="form-check">
                                <asp:CheckBox ID="chkActive" runat="server" CssClass="form-check-input" Checked="true" />
                                <label class="form-check-label">Active</label>
                            </div>
                        </div>

                        <div class="col-12">
                            <label class="form-label">Description</label>
                            <asp:TextBox ID="txtDescription" runat="server" TextMode="MultiLine" Rows="4"
                                CssClass="form-control" placeholder="Short description..." />
                        </div>

                        <div class="col-12">
                            <label class="form-label">Image (optional)</label>
                            <asp:FileUpload ID="fuImage" runat="server" CssClass="form-control" />
                            <div class="text-muted2 small mt-1">Allowed: .jpg .jpeg .png .webp (max 2MB)</div>
                        </div>
                    </div>
                </div>

                <div class="modal-footer">
                   <asp:LinkButton ID="btnSave" runat="server"
    CssClass="btn btn-primary btn-soft btn-pill"
    OnClick="btnSave_Click"
    ValidationGroup="Cat"
    CausesValidation="true">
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