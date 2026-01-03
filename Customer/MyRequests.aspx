<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="MyRequests.aspx.cs"  MasterPageFile="~/Customer/CustomerMaster.master" Inherits="WebApplication1.Customer.MyRequests" %>

 
<asp:Content ID="Content1" ContentPlaceHolderID="TitleContent" runat="server">My Requests</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="container-fluid px-4">

        <div class="d-flex align-items-center justify-content-between mb-3 sh-reveal">
            <div>
                <h1 class="sh-h1 mb-1">My Requests</h1>
                <div class="text-muted">Track approvals and status updates.</div>
            </div>
            <a class="btn sh-btn-primary" href="~/Customer/Explore.aspx">
                <i class="fa-solid fa-plus"></i> New request
            </a>
        </div>

        <asp:Label ID="lblAlert" runat="server" />

        <div class="sh-glass-card p-3 sh-reveal">
            <div class="table-responsive">
                <asp:GridView ID="gv" runat="server" AutoGenerateColumns="false" CssClass="table table-dark table-hover align-middle sh-table"
                    OnRowCommand="gv_RowCommand">
                    <Columns>
                        <asp:BoundField DataField="CreatedAt" HeaderText="Date" DataFormatString="{0:yyyy-MM-dd HH:mm}" />
                        <asp:BoundField DataField="ServiceName" HeaderText="Service" />
                        <asp:BoundField DataField="ProviderName" HeaderText="Provider" />
                        <asp:TemplateField HeaderText="Status">
                            <ItemTemplate>
                                <span class='sh-status <%# Eval("StatusCss") %>'><%# Eval("Status") %></span>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Actions">
                            <ItemTemplate>
                                <a class="btn btn-sm sh-btn-ghost" href='<%# "~/Customer/RequestDetails.aspx?id=" + Eval("RequestId") %>'>
                                    View
                                </a>

                                <asp:LinkButton ID="btnCancel" runat="server" CssClass="btn btn-sm sh-btn-danger ms-1"
                                    CommandName="cancel" CommandArgument='<%# Eval("RequestId") %>'
                                    Visible='<%# Eval("Status").ToString().Equals("Pending", StringComparison.OrdinalIgnoreCase) %>'>
                                    Cancel
                                </asp:LinkButton>
                            </ItemTemplate>
                        </asp:TemplateField>
                    </Columns>
                </asp:GridView>
            </div>
        </div>

    </div>
</asp:Content>
