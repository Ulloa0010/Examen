
<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Menu.aspx.cs" Inherits="Examen.CapaPresentacion.Menu" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Menú - Plataforma de Exámenes</title>

    <link href="../css/Estilos.css" rel="stylesheet" />
</head>

<body class="pagina-menu">
    <form id="form1" runat="server">

        <header class="header">
            <h1>Plataforma de Exámenes</h1>
        </header>

        <main class="container">

            <h2 class="menu-title">Menú principal</h2>

            <section class="menu-grid">

                <article class="menu-card">
                    <h2>Inicio</h2>
                    <p>Regresa a la página principal de la plataforma.</p>
                    <a href="Inicio.aspx" class="menu-link">Ir a inicio</a>
                </article>

                <article class="menu-card">
                    <h2>Realizar examen</h2>
                    <p>Accede a los exámenes disponibles.</p>
                    <a href="Preguntas.aspx" class="menu-link">Comenzar</a>
                </article>

                <article class="menu-card">
                    <h2>Mis resultados</h2>
                    <p>Consulta tus calificaciones e historial.</p>
                    <a href="Notafinal.aspx" class="menu-link">Consultar</a>
                </article>

                <asp:Panel ID="pnlAdministracion" runat="server" Visible="false">

                    <article class="menu-card">
                        <h2>Administración</h2>
                        <p>Gestiona los elementos de la plataforma.</p>
                        <a href="Menu.aspx" class="menu-link">Administrar</a>
                    </article>

                </asp:Panel>

            </section>

            <asp:Button
                ID="btnCerrarSesion"
                runat="server"
                Text="Cerrar sesión"
                CssClass="logout-button"
                OnClick="btnCerrarSesion_Click" />

        </main>

    </form>
</body>
</html>
