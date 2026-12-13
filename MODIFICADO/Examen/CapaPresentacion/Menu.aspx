
<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Menu.aspx.cs" Inherits="Examen.CapaPresentacion.Menu" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Menú - Plataforma de Exámenes</title>

    <style>
        * {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            min-height: 100vh;
            font-family: "Segoe UI", Arial, sans-serif;
            background: #f1f5f9;
            color: #1e293b;
        }

        .header {
            padding: 22px 6%;
            color: white;
            background: #1e3a8a;
        }

        .header h1 {
            margin: 0;
            font-size: 24px;
        }

        .container {
            width: 90%;
            max-width: 1050px;
            margin: 40px auto;
        }

        .menu-title {
            margin-bottom: 25px;
            color: #1e3a8a;
            font-size: 28px;
        }

        .menu-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(230px, 1fr));
            gap: 20px;
        }

        .menu-card {
            padding: 25px;
            background: white;
            border: 1px solid #e2e8f0;
            border-radius: 12px;
            box-shadow: 0 8px 22px rgba(15, 23, 42, 0.06);
        }

        .menu-card h2 {
            margin-top: 0;
            color: #1e3a8a;
            font-size: 20px;
        }

        .menu-card p {
            min-height: 45px;
            color: #64748b;
            line-height: 1.5;
        }

        .menu-link {
            display: inline-block;
            margin-top: 12px;
            padding: 10px 17px;
            color: white;
            background: #1d4ed8;
            border-radius: 7px;
            text-decoration: none;
            font-weight: 600;
        }

        .menu-link:hover {
            background: #1e3a8a;
        }

        .logout-button {
            margin-top: 30px;
            padding: 12px 20px;
            color: white;
            background: #dc2626;
            border: none;
            border-radius: 7px;
            font-weight: 600;
            cursor: pointer;
        }

        .logout-button:hover {
            background: #b91c1c;
        }
    </style>
</head>

<body>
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
