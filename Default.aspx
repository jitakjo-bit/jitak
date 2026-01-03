<%@ Page Language="C#" AutoEventWireup="true"  MasterPageFile="~/Site.Master" CodeBehind="Default.aspx.cs" Inherits="WebApplication1.Default" %>

<asp:Content ID="TitleC" ContentPlaceHolderID="TitleContent" runat="server">
    JITAK | Home
</asp:Content>

<asp:Content ID="MainC" ContentPlaceHolderID="MainContent" runat="server">

 
    <section class="hero-slider">
        <div id="serviceCarousel" class="carousel slide" data-bs-ride="carousel">
            <div class="carousel-indicators">
                <button type="button" data-bs-target="#serviceCarousel" data-bs-slide-to="0" class="active"></button>
                <button type="button" data-bs-target="#serviceCarousel" data-bs-slide-to="1"></button>
                <button type="button" data-bs-target="#serviceCarousel" data-bs-slide-to="2"></button>
            </div>

            <div class="carousel-inner">

       
                <div class="carousel-item active">
                    <img src="img/Slide1.png" class="d-block w-100 slider-img" alt="Electricity Services" />
                    <div class="carousel-overlay"></div>

                    <div class="carousel-caption text-start">
                      
                        <h1 class="display-5 fw-bold mt-2">Jitak web and moblie application</h1>
                        <p class="lead">
                            One platform connecting customers with trusted service providers for all your daily public service needs</p>
                        <div class="d-flex gap-2">
                           
                        </div>
                    </div>
                </div>

              
                <div class="carousel-item">
                    <img src="/assets/img/slide-water.jpg" class="d-block w-100 slider-img" alt="Water Services" />
                    <div class="carousel-overlay"></div>

                    <div class="carousel-caption text-start">
                        <span class="badge bg-light text-dark border">Fast booking</span>
                        <h1 class="display-5 fw-bold mt-2">Plumbing & Water Services</h1>
                        <p class="lead">
                            Leaks, filters, plumbing maintenance — request now and get quick responses.
                        </p>
                        <div class="d-flex gap-2">
                            <a class="btn btn-primary btn-rounded px-4" href="/Categories.aspx">View categories</a>
                            <a class="btn btn-outline-light btn-rounded px-4" href="/Login.aspx">Login</a>
                        </div>
                    </div>
                </div>

               
                <div class="carousel-item">
                    <img src="/assets/img/slide-home.jpg" class="d-block w-100 slider-img" alt="Home Repair" />
                    <div class="carousel-overlay"></div>

                    <div class="carousel-caption text-start">
                        <span class="badge bg-light text-dark border">Easy to use</span>
                        <h1 class="display-5 fw-bold mt-2">Home Repair & Maintenance</h1>
                        <p class="lead">
                            Choose a service, send your request, and rate the experience.
                        </p>
                        <div class="d-flex gap-2">
                            <a class="btn btn-primary btn-rounded px-4" href="/Register.aspx">Get started</a>
                            <a class="btn btn-outline-light btn-rounded px-4" href="/About.aspx">About ServiceHub</a>
                        </div>
                    </div>
                </div>

            </div>

            <button class="carousel-control-prev" type="button" data-bs-target="#serviceCarousel" data-bs-slide="prev">
                <span class="carousel-control-prev-icon"></span>
            </button>
            <button class="carousel-control-next" type="button" data-bs-target="#serviceCarousel" data-bs-slide="next">
                <span class="carousel-control-next-icon"></span>
            </button>
        </div>
    </section>
 
    <section class="py-5">
        <div class="container">
            <div class="row g-4 align-items-center">

                <div class="col-lg-9">
                    <h2 class="fw-bold mb-3">What is Jitak?</h2>
                    <p class="text-muted fs-5">
                        Jitak is a platform that connects customers with trusted service providers across multiple categories.
                        You can browse services, send requests, and receive approvals from providers — all in one place.
                    </p>

                    <div class="row g-3 mt-3">
                        <div class="col-md-4">
                            <div class="info-card">
                                <div class="info-icon"><i class="fa-solid fa-layer-group"></i></div>
                                <div class="fw-semibold">Browse categories</div>
                                <div class="text-muted small">Electricity, Water, AC, Home Repair…</div>
                            </div>
                        </div>

                        <div class="col-md-4">
                            <div class="info-card">
                                <div class="info-icon"><i class="fa-solid fa-paper-plane"></i></div>
                                <div class="fw-semibold">Send requests</div>
                                <div class="text-muted small">Add details, location, and preferred time.</div>
                            </div>
                        </div>

                        <div class="col-md-4">
                            <div class="info-card">
                                <div class="info-icon"><i class="fa-solid fa-circle-check"></i></div>
                                <div class="fw-semibold">Get it done</div>
                                <div class="text-muted small">Providers approve and complete your service.</div>
                            </div>
                        </div>
                    </div>
                </div>

           
              

            </div>
        </div>
    </section>

</asp:Content>