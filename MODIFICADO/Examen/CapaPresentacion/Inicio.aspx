
<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Inicio.aspx.cs" Inherits="Examen.CapaPresentacion.Inicio" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Inicio - Plataforma de Exámenes</title>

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
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 20px 6%;
            color: white;
            background: #1e3a8a;
        }

        .header h1 {
            margin: 0;
            font-size: 23px;
        }

        .logout-button {
            padding: 10px 18px;
            color: white;
            background: #dc2626;
            border: none;
            border-radius: 7px;
            cursor: pointer;
            font-weight: 600;
        }

        .logout-button:hover {
            background: #b91c1c;
        }

        .container {
            width: 90%;
            max-width: 1100px;
            margin: 45px auto;
        }

        .welcome {
            margin-bottom: 35px;
        }

        .welcome h2 {
            margin-bottom: 8px;
            color: #1e3a8a;
            font-size: 30px;
        }

        .welcome p {
            color: #64748b;
            font-size: 16px;
        }

        .cards {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(230px, 1fr));
            gap: 22px;
        }

        .card {
            padding: 28px;
            background: white;
            border: 1px solid #e2e8f0;
            border-radius: 14px;
            box-shadow: 0 8px 22px rgba(15, 23, 42, 0.06);
        }

        .card h3 {
            margin-top: 0;
            color: #1e3a8a;
            font-size: 20px;
        }

        .card p {
            min-height: 48px;
            color: #64748b;
            line-height: 1.5;
        }

        .card-button {
            display: inline-block;
            margin-top: 12px;
            padding: 11px 18px;
            color: white;
            background: #1d4ed8;
            border-radius: 7px;
            text-decoration: none;
            font-weight: 600;
        }

        .card-button:hover {
            background: #1e3a8a;
        }

        @media (max-width: 600px) {
            .header {
                flex-direction: column;
                gap: 15px;
                text-align: center;
            }

            .welcome h2 {
                font-size: 25px;
            }
        }
    </style>
</head>

<body>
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
                    <a href="Notafinal.aspx" class="card-button">Consultar</a>
                </article>

                <article class="card">
                    <h3>Menú principal</h3>
                    <p>Accede a las opciones generales de la plataforma.</p>
                    <a href="Menu.aspx" class="card-button">Ver menú</a>
                </article>

                <asp:Panel ID="pnlAdministracion" runat="server" Visible="false">
                    <article class="card">
                        <h3>Administración</h3>
                        <p>Gestiona usuarios, roles, tipos, preguntas y respuestas.</p>
                        <a href="Menu.aspx" class="card-button">Administrar</a>
                    </article>
                </asp:Panel>

            </section>

        </main>

    </form>
</body>
</html>
