<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Customer.aspx.cs" MasterPageFile="~/Site.Master" Inherits="WebApplication1.Customer" %>


<asp:Content ID="Content1" runat="server" ContentPlaceHolderID="MainContent">

    <div class="container mt-5">
        <h2 class="text-center mb-5">Choose a Service</h2>

        <div class="row g-3 text-center">

            <!-- Gas -->
            <div class="col-md-2">
                <a href="Customer/Gas.aspx" class="service-card">
                    <img src="img/Gas cylinders.png" width="100" height="100" class="img-fluid rounded shadow" />
                    <h6 class="mt-2">Gas Cylinders</h6>
                </a>
            </div>

            <!-- Water -->
            <div class="col-md-2">
                <a href="Customer/Water.aspx" class="service-card">
                    <img src="img/water tanks.png" width="100" height="100" class="img-fluid rounded shadow" />
                    <h6 class="mt-2">Water Tanks</h6>
                </a>
            </div>

            <!-- Septic -->
            <div class="col-md-2">
                <a href="Customer/Septic.aspx" class="service-card">
                    <img src="img/septic tanks.png"width="100" height="100" class="img-fluid rounded shadow" />
                    <h6 class="mt-2">Septic Tanks</h6>
                </a>
            </div>

            <!-- plumber -->
            <div class="col-md-2">
                <a href="Customer/OtherServices.aspx" class="service-card">
                    <img src="img/plumber1.png"width="100" height="100" class="img-fluid rounded shadow" />
                    <h6 class="mt-2">plumber</h6>
                </a>
            </div>
              <!-- air conditioning technician -->
  <div class="col-md-2">
      <a href="Customer/Septic.aspx" class="service-card">
          <img src="img/air conditioning technician.png" width="100" height="100" class="img-fluid rounded shadow" />
          <h6 class="mt-1">Air conditioning</h6>
      </a>
  </div>
              <!-- electrical engineer -->
  <div class="col-md-2">
      <a href="Customer/Septic.aspx" class="service-card">
          <img src="img/electrical engineer.png" width="100" height="100" class="img-fluid rounded shadow" />
          <h6 class="mt-2">electrical engineer</h6>
      </a>
  </div>

        </div>
    </div>

</asp:Content>
