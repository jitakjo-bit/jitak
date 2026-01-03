<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Login.aspx.cs" MasterPageFile="Site.Master"  Inherits="WebApplication1.Login" %>

<asp:Content ID="TitleC" ContentPlaceHolderID="TitleContent" runat="server">
   JITAK | Login
</asp:Content>

<asp:Content ID="MainC" ContentPlaceHolderID="MainContent" runat="server">

    <section class="py-5">
        <div class="container-xl">
            <div class="row g-4 align-items-stretch justify-content-center">

 
                <div class="col-lg-5">
                    <div class="auth-side h-100 reveal animate-fadeUp delay-1">
                        <div class="d-flex align-items-center gap-2 mb-3">
                            <span><img  class="brand-badge float" src ="img/Jitak-black.png" width="50" height="50"/></span>
                            <div class="fw-bold fs-4">Welcome back</div>
                        </div>

                        <p class="text-muted fs-5 mb-4">
                            Login to manage your requests, track approvals, and connect with trusted providers.
                        </p>

                        <div class="d-flex gap-3 mb-3 reveal">
                            <div class="info-icon"><i class="fa-solid fa-lock"></i></div>
                            <div>
                                <div class="fw-semibold">Secure login</div>
                                <div class="text-muted small">Passwords are stored as hash + salt for security.</div>
                            </div>
                        </div>

                        <div class="d-flex gap-3 mb-3 reveal">
                            <div class="info-icon"><i class="fa-solid fa-bolt"></i></div>
                            <div>
                                <div class="fw-semibold">Fast access</div>
                                <div class="text-muted small">Get to your dashboard instantly.</div>
                            </div>
                        </div>

                        <div class="mt-4 text-muted small reveal">
                           
                        </div>
                    </div>
                </div>

         
                <div class="col-lg-6">
                    <div class="auth-card reveal animate-fadeUp delay-2">

                        <div class="mb-3">
                            <h1 class="h3 fw-bold mb-1 animate-fadeUp delay-1">Login</h1>
                            <div class="text-muted animate-fadeUp delay-2">Enter your email and password.</div>
                        </div>
 
                        <asp:Panel ID="pnlSuccess" runat="server" Visible="false" CssClass="alert alert-success">
                            <i class="fa-solid fa-circle-check me-2"></i>
                            <asp:Label ID="lblSuccess" runat="server" />
                        </asp:Panel>

                        <asp:Panel ID="pnlError" runat="server" Visible="false" CssClass="alert alert-danger">
                            <i class="fa-solid fa-triangle-exclamation me-2"></i>
                            <asp:Label ID="lblError" runat="server" />
                        </asp:Panel>

                        <div class="row g-3">

                            <div class="col-12 reveal">
                                <label class="form-label">Email</label>
                                <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control" TextMode="Email" placeholder="name@example.com" />
                                <asp:RequiredFieldValidator ID="rfvEmail" runat="server"
                                    ControlToValidate="txtEmail" Display="Dynamic"
                                    ErrorMessage="Email is required." CssClass="text-danger small" />
                                <asp:RegularExpressionValidator ID="revEmail" runat="server"
                                    ControlToValidate="txtEmail" Display="Dynamic"
                                    ValidationExpression="^[^@\s]+@[^@\s]+\.[^@\s]+$"
                                    ErrorMessage="Enter a valid email." CssClass="text-danger small" />
                            </div>

                            <div class="col-12 reveal">
                                <label class="form-label">Password</label>
                                <div class="input-group">
                                    <asp:TextBox ID="txtPassword" runat="server" CssClass="form-control" TextMode="Password" placeholder="Your password" />
                                    <button type="button" class="btn btn-outline-secondary" onclick="togglePassword('MainC_txtPassword')">
                                        <i class="fa-regular fa-eye"></i>
                                    </button>
                                </div>
                                <asp:RequiredFieldValidator ID="rfvPass" runat="server"
                                    ControlToValidate="txtPassword" Display="Dynamic"
                                    ErrorMessage="Password is required." CssClass="text-danger small" />
                            </div>

                            <div class="col-12 d-flex justify-content-between align-items-center reveal">
                                <div class="form-check">
                                    <asp:CheckBox ID="chkRemember" runat="server" CssClass="form-check-input" />
                                    <label class="form-check-label">Remember me</label>
                                </div>

                                <a href="/ForgotPassword.aspx" class="link-primary small fw-semibold">Forgot password?</a>
                            </div>

                            <div class="col-12 d-grid reveal">
                                <asp:Button ID="btnLogin" runat="server" NavigateUrl="~/Customer.aspx" CssClass="btn btn-primary btn-lg btn-rounded"
                                    Text="Login →" OnClick="btnLogin_Click" />
                            </div>

                            <div class="col-12 text-center text-muted small reveal">
                                New here? <a href="/Register.aspx" class="link-primary fw-semibold">Create an account</a>
                            </div>

                        </div>

                    </div>
                </div>

            </div>
        </div>
    </section>

</asp:Content>

<asp:Content ID="ScriptsC" ContentPlaceHolderID="ScriptsContent" runat="server">
    <script>
        function togglePassword(id) {
            const el = document.getElementById(id);
            if (!el) return;
            el.type = (el.type === "password") ? "text" : "password";
        }
    </script>
</asp:Content>