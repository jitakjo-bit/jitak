<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Profile.aspx.cs"  MasterPageFile="~/Customer/CustomerMaster.master" Inherits="WebApplication1.Customer.Profile" %>

 
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        :root{
            --bg1:#071023; --bg2:#08162d; --card: rgba(255,255,255,.08);
            --stroke: rgba(255,255,255,.14); --text:#e9eefb; --muted: rgba(233,238,251,.72);
            --primary:#4f7cff; --primary2:#7c5cff; --danger:#ff5a7a; --ok:#2be7a7;
        }
        .p-wrap{
            min-height: calc(100vh - 120px);
            padding: 34px 18px 50px;
            background:
                radial-gradient(1100px 520px at 18% 12%, rgba(79,124,255,.22), transparent 55%),
                radial-gradient(900px 520px at 72% 20%, rgba(124,92,255,.22), transparent 55%),
                radial-gradient(650px 420px at 60% 72%, rgba(43,231,167,.14), transparent 55%),
                linear-gradient(135deg, var(--bg1), var(--bg2));
        }
        .p-container{ max-width:1100px; margin:0 auto; }
        .p-hero{
            display:flex; gap:18px; align-items:flex-end; justify-content:space-between;
            margin-bottom:18px;
        }
        .p-title{
            margin:0; font-size:40px; letter-spacing:-.02em; color:var(--text);
            line-height:1.05;
        }
        .p-sub{ margin:10px 0 0; color:var(--muted); max-width:680px; }
        .p-chip{
            display:inline-flex; align-items:center; gap:8px;
            padding:10px 12px; border-radius:999px;
            background: rgba(255,255,255,.06);
            border:1px solid rgba(255,255,255,.12);
            color: var(--text);
            backdrop-filter: blur(10px);
            transform: translateY(6px);
            opacity:0;
            animation: fadeUp .6s ease forwards .08s;
        }
        .p-chip i{ opacity:.9; }

        .p-grid{ display:grid; grid-template-columns: 1.25fr .95fr; gap:18px; }
        @media(max-width: 992px){ .p-grid{ grid-template-columns:1fr; } }

        .p-card{
            border-radius:18px;
            background: var(--card);
            border:1px solid var(--stroke);
            box-shadow: 0 18px 50px rgba(0,0,0,.35);
            backdrop-filter: blur(14px);
            overflow:hidden;
            transform: translateY(10px);
            opacity:0;
        }
        .reveal{ animation: fadeUp .7s ease forwards; }
        .p-card-h{
            padding:16px 18px;
            display:flex; align-items:center; justify-content:space-between;
            border-bottom:1px solid rgba(255,255,255,.10);
        }
        .p-card-h strong{ color:var(--text); font-size:15px; }
        .p-card-b{ padding:16px 18px 18px; }

        .p-row{ display:grid; grid-template-columns:1fr 1fr; gap:12px; }
        @media(max-width: 600px){ .p-row{ grid-template-columns:1fr; } }

        .p-label{ display:block; font-size:12px; color:rgba(233,238,251,.78); margin:0 0 6px; }
        .p-input{
            width:100%;
            padding:12px 12px;
            border-radius:12px;
            background: rgba(0,0,0,.18);
            border:1px solid rgba(255,255,255,.14);
            color: var(--text);
            outline:none;
            transition: .2s ease;
        }
        .p-input:focus{
            border-color: rgba(79,124,255,.6);
            box-shadow: 0 0 0 4px rgba(79,124,255,.15);
            background: rgba(0,0,0,.22);
        }
        .p-input[readonly]{
            opacity:.85; cursor:not-allowed;
        }

        .p-actions{ display:flex; gap:10px; align-items:center; margin-top:14px; }
        .p-btn{
            display:inline-flex; align-items:center; justify-content:center; gap:8px;
            padding:12px 14px; border-radius:12px;
            border:1px solid rgba(255,255,255,.14);
            background: rgba(255,255,255,.06);
            color: var(--text);
            text-decoration:none;
            cursor:pointer;
            transition:.2s ease;
            user-select:none;
        }
        .p-btn:hover{ transform: translateY(-1px); background: rgba(255,255,255,.09); }
        .p-btn-primary{
            background: linear-gradient(135deg, var(--primary), var(--primary2));
            border-color: rgba(255,255,255,.14);
            box-shadow: 0 14px 35px rgba(79,124,255,.18);
        }
        .p-btn-primary:hover{ box-shadow: 0 18px 45px rgba(79,124,255,.22); }
        .p-btn-full{ width:100%; }

        .p-note{
            margin-top:12px;
            padding:12px 12px;
            border-radius:12px;
            background: rgba(43,231,167,.10);
            border: 1px solid rgba(43,231,167,.22);
            color: rgba(233,238,251,.92);
            font-size:13px;
        }

        .p-alert{
            margin: 0 0 14px;
            padding: 12px 14px;
            border-radius: 14px;
            border: 1px solid rgba(255,255,255,.14);
            background: rgba(255,255,255,.06);
            color: var(--text);
            backdrop-filter: blur(10px);
            animation: fadeUp .45s ease forwards;
        }
        .p-alert-danger{
            border-color: rgba(255,90,122,.35);
            background: rgba(255,90,122,.10);
        }
        .p-alert-success{
            border-color: rgba(43,231,167,.35);
            background: rgba(43,231,167,.10);
        }

        @keyframes fadeUp{
            from{ opacity:0; transform: translateY(10px); }
            to{ opacity:1; transform: translateY(0); }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="p-wrap">
        <div class="p-container">

            <div class="p-hero">
                <div>
                    <h1 class="p-title">My Profile</h1>
                    <p class="p-sub">Update your information and keep your account secure.</p>
                </div>
                <div class="p-chip">
                    <i class="fa-solid fa-shield"></i>
                    Secure account • Customer
                </div>
            </div>

            <asp:Literal ID="litAlert" runat="server" />

            <div class="p-grid">
                <!-- Personal info -->
                <div class="p-card" id="cardProfile">
                    <div class="p-card-h">
                        <strong><i class="fa-solid fa-user me-2"></i> Personal details</strong>
                        <span style="color:rgba(233,238,251,.65); font-size:12px;">Keep it up to date</span>
                    </div>
                    <div class="p-card-b">
                        <div class="p-row">
                            <div>
                                <label class="p-label">Full name</label>
                                <asp:TextBox ID="txtFullName" runat="server" CssClass="p-input" />
                            </div>

                            <div>
                                <label class="p-label">Phone</label>
                                <asp:TextBox ID="txtPhone" runat="server" CssClass="p-input" />
                            </div>

                            <div style="grid-column: 1 / -1;">
                                <label class="p-label">Email (cannot be changed)</label>
                                <asp:TextBox ID="txtEmail" runat="server" CssClass="p-input" ReadOnly="true" />
                            </div>
                        </div>

                        <div class="p-actions">
                            <asp:Button ID="btnSaveProfile" runat="server" Text="Save changes"
                                CssClass="p-btn p-btn-primary" OnClick="btnSaveProfile_Click" />
                            <a class="p-btn" href="Explore.aspx"><i class="fa-solid fa-magnifying-glass"></i> Explore services</a>
                        </div>
                    </div>
                </div>

                <!-- Security -->
                <div class="p-card" id="cardSecurity">
                    <div class="p-card-h">
                        <strong><i class="fa-solid fa-lock me-2"></i> Security</strong>
                        <span style="color:rgba(233,238,251,.65); font-size:12px;">Change password</span>
                    </div>
                    <div class="p-card-b">
                        <div style="margin-bottom:12px;">
                            <label class="p-label">Current password</label>
                            <asp:TextBox ID="txtCurrentPassword" runat="server" TextMode="Password" CssClass="p-input" />
                        </div>

                        <div style="margin-bottom:12px;">
                            <label class="p-label">New password</label>
                            <asp:TextBox ID="txtNewPassword" runat="server" TextMode="Password" CssClass="p-input" />
                        </div>

                        <div style="margin-bottom:12px;">
                            <label class="p-label">Confirm new password</label>
                            <asp:TextBox ID="txtConfirmPassword" runat="server" TextMode="Password" CssClass="p-input" />
                        </div>

                        <div class="p-note">
                            <i class="fa-solid fa-circle-info me-2"></i>
                            Use 8+ characters (letters + numbers recommended).
                        </div>

                        <div style="margin-top:12px;">
                            <asp:Button ID="btnChangePassword" runat="server" Text="Update password"
                                CssClass="p-btn p-btn-primary p-btn-full" OnClick="btnChangePassword_Click" />
                        </div>
                    </div>
                </div>
            </div>

        </div>
    </div>

    <script>
        // simple reveal animation
        window.addEventListener('DOMContentLoaded', function () {
            document.getElementById('cardProfile').classList.add('reveal');
            setTimeout(() => document.getElementById('cardSecurity').classList.add('reveal'), 120);
        });
    </script>
</asp:Content>
