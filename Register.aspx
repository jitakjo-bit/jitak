<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Register.aspx.cs"  MasterPageFile="Site.Master"  Inherits="WebApplication1.Register" %>

 
<asp:Content ID="TitleC" ContentPlaceHolderID="TitleContent" runat="server">
    JITAK | Register
</asp:Content>

<asp:Content ID="MainC" ContentPlaceHolderID="MainContent" runat="server">

    <section class="py-5">
        <div class="container-xl">
            <div class="row g-4 align-items-stretch justify-content-center">
 
                <div class="col-lg-5">
                    <div class="auth-side h-100 reveal animate-fadeUp delay-1">
                        <div class="d-flex align-items-center gap-2 mb-3">
                            <span><img  class="brand-badge float" src ="img/Jitak-black.png" width="50" height="50"/></span>
                            <div class="fw-bold fs-4">Join Jitak</div>
                        </div>

                        <p class="text-muted fs-5 mb-4 animate-fadeUp delay-2">
                            Create your account to book trusted services or become a provider and receive requests.
                        </p>

                        <div class="auth-bullets">
                            <div class="d-flex gap-3 mb-3 reveal">
                                <div class="info-icon"><i class="fa-solid fa-shield-halved"></i></div>
                                <div>
                                    <div class="fw-semibold">Trusted &amp; verified</div>
                                    <div class="text-muted small">Providers can be verified by the admin panel.</div>
                                </div>
                            </div>

                            <div class="d-flex gap-3 mb-3 reveal">
                                <div class="info-icon"><i class="fa-solid fa-bolt"></i></div>
                                <div>
                                    <div class="fw-semibold">Fast booking</div>
                                    <div class="text-muted small">Send a request in under a minute.</div>
                                </div>
                            </div>

                            <div class="d-flex gap-3 reveal">
                                <div class="info-icon"><i class="fa-solid fa-star"></i></div>
                                <div>
                                    <div class="fw-semibold">Ratings &amp; reviews</div>
                                    <div class="text-muted small">Build trust with real customer feedback.</div>
                                </div>
                            </div>
                        </div>

                        <div class="mt-4 text-muted small reveal">
                            Already have an account?
                            <a href="/Login.aspx" class="link-primary fw-semibold">Login</a>
                        </div>
                    </div>
                </div>

         
                <div class="col-lg-6">
                    <div class="auth-card reveal animate-fadeUp delay-2">

                        <div class="d-flex justify-content-between align-items-start mb-3">
                            <div>
                                <h1 class="h3 fw-bold mb-1 animate-fadeUp delay-1">Create an account</h1>
                                <div class="text-muted animate-fadeUp delay-2">It only takes a minute.</div>
                            </div>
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
                                <label class="form-label">Account type</label>
                                <asp:RadioButtonList ID="rblRole" runat="server" RepeatDirection="Horizontal"
                                    CssClass="role-pills" AutoPostBack="true" OnSelectedIndexChanged="rblRole_SelectedIndexChanged">
                                    <asp:ListItem Text="Customer" Value="User" Selected="True" />
                                    <asp:ListItem Text="Provider" Value="Provider" />
                                </asp:RadioButtonList>
                            </div>

                            <div class="col-12 reveal">
                                <label class="form-label">Full name</label>
                                <asp:TextBox ID="txtFullName" runat="server" CssClass="form-control" placeholder="e.g. John Smith" />
                                <asp:RequiredFieldValidator ID="rfvName" runat="server"
                                    ControlToValidate="txtFullName" Display="Dynamic"
                                    ErrorMessage="Full name is required." CssClass="text-danger small" />
                            </div>

                            <div class="col-md-6 reveal">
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

                            <div class="col-md-6 reveal">
                                <label class="form-label">Phone (optional)</label>
                                <asp:TextBox ID="txtPhone" runat="server" CssClass="form-control" placeholder="+962..." />
                            </div>

                            <div class="col-md-6 reveal">
                                <label class="form-label">Password</label>
                                <div class="input-group">
                                    <asp:TextBox ID="txtPassword" runat="server" CssClass="form-control" TextMode="Password" placeholder="Minimum 8 characters" />
                                    <button type="button" class="btn btn-outline-secondary" onclick="togglePassword('MainC_txtPassword')">
                                        <i class="fa-regular fa-eye"></i>
                                    </button>
                                </div>
                                <div class="text-muted small mt-1">Use at least 8 characters with numbers.</div>

                                <asp:RequiredFieldValidator ID="rfvPass" runat="server"
                                    ControlToValidate="txtPassword" Display="Dynamic"
                                    ErrorMessage="Password is required." CssClass="text-danger small" />
                            </div>

                            <div class="col-md-6 reveal">
                                <label class="form-label">Confirm password</label>
                                <div class="input-group">
                                    <asp:TextBox ID="txtConfirm" runat="server" CssClass="form-control" TextMode="Password" placeholder="Repeat password" />
                                    <button type="button" class="btn btn-outline-secondary" onclick="togglePassword('MainC_txtConfirm')">
                                        <i class="fa-regular fa-eye"></i>
                                    </button>
                                </div>
                                <asp:CompareValidator ID="cvPass" runat="server"
                                    ControlToCompare="txtPassword" ControlToValidate="txtConfirm"
                                    Display="Dynamic" ErrorMessage="Passwords do not match."
                                    CssClass="text-danger small" />
                            </div>
 
                            <asp:Panel ID="pnlProviderExtra" runat="server" CssClass="col-12 reveal" Visible="false">
                                <div class="alert alert-info mb-0">
                                    <i class="fa-solid fa-circle-info me-2"></i>
                                    Providers can complete their profile after registration.
                                </div>
                            </asp:Panel>

                            <div class="col-12 reveal">
                                <div class="form-check">
                                    <asp:CheckBox ID="chkTerms" runat="server" CssClass="form-check-input" />
                                    <label class="form-check-label">
                                        I agree to the <a href="/Terms.aspx" class="link-primary">Terms</a> and
                                        <a href="/Privacy.aspx" class="link-primary">Privacy Policy</a>.
                                    </label>
                                </div>
                            </div>

                            <div class="col-12 d-grid reveal">
                                <asp:Button ID="btnRegister" runat="server"
                                    CssClass="btn btn-primary btn-lg btn-rounded"
                                    Text="Create account →" OnClick="btnRegister_Click" />
                            </div>

                            <div class="col-12 text-center text-muted small reveal">
                                Already have an account? <a href="/Login.aspx" class="link-primary fw-semibold">Login</a>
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