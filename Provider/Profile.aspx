<%@ Page Language="C#" AutoEventWireup="true"
    MasterPageFile="~/Provider/ProviderMaster.Master"
    CodeBehind="Profile.aspx.cs"
    Inherits="WebApplication1.Provider.Profile" %>

<asp:Content ID="cHead" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
        .page-wrap{max-width:1050px;margin:0 auto;}
        .page-title{display:flex;align-items:flex-end;justify-content:space-between;gap:12px;margin:10px 0 14px}
        .page-title h1{margin:0;font-size:34px;letter-spacing:.2px}
        .muted{opacity:.75}
        .cardx{
            border:1px solid rgba(255,255,255,.10);
            background:rgba(255,255,255,.06);
            backdrop-filter: blur(10px);
            border-radius:16px;
            box-shadow: 0 18px 50px rgba(0,0,0,.35);
            padding:16px;
            animation: fadeUp .45s ease both;
        }
        @keyframes fadeUp{from{opacity:0;transform:translateY(10px)}to{opacity:1;transform:none}}
        .grid{display:grid;grid-template-columns: 1fr 1fr;gap:14px}
        @media(max-width:900px){.grid{grid-template-columns:1fr}}
        .field label{display:block;margin:0 0 6px;font-weight:600}
        .in{
            width:100%;
            border:1px solid rgba(255,255,255,.12);
            background:rgba(255,255,255,.05);
            color:#e8eefc;
            padding:12px 12px;
            border-radius:14px;
            outline:none;
        }
        .in:focus{border-color: rgba(79,107,255,.45); box-shadow: 0 0 0 3px rgba(79,107,255,.12)}
        .row-actions{display:flex;gap:10px;flex-wrap:wrap;margin-top:12px}
        .btnx{
            border:1px solid rgba(255,255,255,.12);
            background:rgba(255,255,255,.06);
            color:#e8eefc;
            padding:10px 14px;
            border-radius:14px;
            cursor:pointer;
            transition:.18s ease;
            display:inline-flex;align-items:center;gap:8px;
        }
        .btnx:hover{transform:translateY(-1px);background:rgba(255,255,255,.09)}
        .btnx.primary{background:rgba(79,107,255,.22);border-color:rgba(79,107,255,.35)}
        .badge{
            padding:6px 10px;border-radius:999px;font-size:12px;
            border:1px solid rgba(255,255,255,.12);
            background:rgba(255,255,255,.06);
        }
        .badge.pending{border-color:rgba(234,179,8,.35);background:rgba(234,179,8,.12)}
        .badge.approved{border-color:rgba(34,197,94,.35);background:rgba(34,197,94,.12)}
        .badge.rejected{border-color:rgba(239,68,68,.35);background:rgba(239,68,68,.12)}
        .alertx{
            margin:0 0 12px;
            padding:10px 12px;border-radius:14px;
            border:1px solid rgba(255,255,255,.12);
            background:rgba(255,255,255,.05);
        }
        .alertx.danger{border-color:rgba(239,68,68,.35);background:rgba(239,68,68,.12)}
        .alertx.success{border-color:rgba(34,197,94,.35);background:rgba(34,197,94,.12)}
        .hint{font-size:12px;opacity:.75;margin-top:6px}
        .logo-prev{width:110px;height:110px;border-radius:18px;object-fit:cover;border:1px solid rgba(255,255,255,.12);background:rgba(255,255,255,.03)}
    </style>
</asp:Content>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-wrap">
        <div class="page-title">
            <div>
                <h1>Provider Profile</h1>
                <div class="muted">Complete your profile and submit for approval.</div>
            </div>
            <div>
                <asp:Literal ID="litStatusBadge" runat="server" />
            </div>
        </div>

        <asp:Literal ID="litAlert" runat="server" />

        <div class="cardx">
            <div class="grid">
                <div class="field">
                    <label>Display name</label>
                    <asp:TextBox ID="txtDisplayName" runat="server" CssClass="in" />
                    <div class="hint">This name will appear to customers.</div>
                </div>

                <div class="field">
                    <label>City</label>
                    <asp:TextBox ID="txtCity" runat="server" CssClass="in" />
                </div>

                <div class="field" style="grid-column:1/-1;">
                    <label>Bio</label>
                    <asp:TextBox ID="txtBio" runat="server" CssClass="in" TextMode="MultiLine" Rows="5" />
                </div>

                <div class="field">
                    <label>Logo (optional)</label>
                    <asp:FileUpload ID="fuLogo" runat="server" CssClass="in" />
                    <div class="hint">jpg / png</div>
                </div>

                <div class="field">
                    <label>Current logo</label>
                    <asp:Image ID="imgLogo" runat="server" CssClass="logo-prev" />
                </div>
            </div>

            <div class="row-actions">
                <asp:LinkButton ID="btnSave" runat="server" CssClass="btnx primary" OnClick="btnSave_Click">
                    <i class="fa-solid fa-floppy-disk"></i> Save & Submit
                </asp:LinkButton>

                <asp:LinkButton ID="btnReload" runat="server" CssClass="btnx" OnClick="btnReload_Click">
                    <i class="fa-solid fa-rotate"></i> Reload
                </asp:LinkButton>
            </div>
        </div>
    </div>
</asp:Content>
