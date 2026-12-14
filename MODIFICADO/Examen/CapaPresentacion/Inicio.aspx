
<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Inicio.aspx.cs" Inherits="Examen.CapaPresentacion.Inicio" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Inicio - Plataforma de Exámenes</title>

    <link href="../css/Estilos.css" rel="stylesheet" />
</head>

<body class="pagina-inicio">
    <form id="form1" runat="server">

        <header class="header">
            <h1>Plataforma de Exámenes</h1>

            <asp:Button
                ID="btnCerrarSesion"
                runat="server"
                Text="Cerrar sesión"
                CssClass="logout-button"
                OnClick="btnCerrarSesion_Click" />
        </header>

        <main class="container">

            <section class="welcome">
                <h2>¡Bienvenido, <asp:Label ID="lblNombre" runat="server" />!</h2>
                <p>Selecciona una opción para continuar.</p>
            </section>

            <section class="cards">

                <article class="card">
                    <h3>Realizar examen</h3>
                    <p>Accede a los exámenes disponibles y responde sus preguntas.</p>
                    <a href="Preguntas.aspx" class="card-button">Comenzar</a>
                </article>
                <article class="card">
                    <h3>Mis resultados</h3>
                    <p>Consulta tus calificaciones y el historial de tus exámenes.</p>
                    <a href="Historial.aspx" class="card-button">Consultar</a
                </article>
                <!--
                <article class="card">
                    <h3>Menú principal</h3>
                    <p>Accede a las opciones generales de la plataforma.</p>
                    <a href="Menu.aspx" class="card-button">Ver menú</a>
                </article>
                    -->
                <asp:Panel ID="pnlAdministracion" runat="server" Visible="false">

                    <article class="card">
                        <h3>Administración de roles</h3>
                        <p>Gestiona los roles registrados en la plataforma.</p>
                        <a href="CatalogoRoles.aspx" class="card-button">Administrar roles</a>
                    </article>

                    <article class="card">
                        <h3>Administración de tipos</h3>
                        <p>Gestiona los tipos registrados en la plataforma.</p>
                        <a href="CatalogoTipos.aspx" class="card-button">Administrar tipos</a>
                    </article>

                    <article class="card">
                        <h3>Administración de personas</h3>
                        <p>Registra y administra las personas del sistema.</p>
                        <a href="CatalogoPersonas.aspx" class="card-button">Administrar personas</a>
                    </article>

                                        <article class="card">
                        <h3>Administración de usuarios</h3>
                        <p>Registra y administra las cuentas de usuario.</p>
                        <a href="CatalogoUsuarios.aspx" class="card-button">
                            Administrar usuarios
                        </a>
                    </article>

                    <article class="card">
                        <h3>Administración de preguntas</h3>
                        <p>Gestiona las preguntas y sus respuestas.</p>
                        <a href="CatalogoPreguntas.aspx" class="card-button">
                            Administrar preguntas
                        </a>
                    </article>

                </asp:Panel>

            </section>

        </main>

    </form>
</body>
</html>
