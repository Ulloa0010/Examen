
<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Login.aspx.cs" Inherits="Examen.CapaPresentacion.Login" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Iniciar sesión - Plataforma de Exámenes</title>

    <style>
        * {  
            box-sizing: border-box;
        }

        body {
            margin: 0;
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 20px;
            font-family: "Segoe UI", Arial, sans-serif;
            background: linear-gradient(135deg, #eff6ff, #dbeafe, #e2e8f0);
        }

        .login-card {
            width: 100%;
            max-width: 420px;
            padding: 38px;
            background: #ffffff;
            border-radius: 16px;
            box-shadow: 0 18px 45px rgba(15, 23, 42, 0.12);
        }

        .login-title {
            margin: 0 0 8px;
            color: #1e3a8a;
            text-align: center;
            font-size: 28px;
        }

        .login-subtitle {
            margin-bottom: 30px;
            color: #64748b;
            text-align: center;
        }

        .field {
            margin-bottom: 20px;
        }

        .field label {
            display: block;
            margin-bottom: 8px;
            color: #1e293b;
            font-weight: 600;
        }

        .field input {
            width: 100%;
            padding: 12px;
            border: 1px solid #cbd5e1;
            border-radius: 8px;
            font-size: 15px;
        }

        .field input:focus {
            outline: none;
            border-color: #1d4ed8;
            box-shadow: 0 0 0 3px rgba(29, 78, 216, 0.15);
        }

        .login-button {
            width: 100%;
            padding: 13px;
            color: #ffffff;
            background: #1d4ed8;
            border: none;
            border-radius: 8px;
            font-size: 16px;
            font-weight: 600;
            cursor: pointer;
        }

        .login-button:hover {
            background: #1e3a8a;
        }

        .error-message {
            display: block;
            margin-top: 18px;
            color: #dc2626;
            text-align: center;
        }

        @media (max-width: 480px) {
            .login-card {
                padding: 26px;
            }
        }
    </style>
</head>

<body>
    <form id="form1" runat="server">

        <div class="login-card">

            <h1 class="login-title">Bienvenido</h1>

            <p class="login-subtitle">
                Plataforma de Exámenes
            </p>

            <div class="field">
                <label for="txtCorreo">Correo electrónico</label>

                <asp:TextBox
                    ID="txtCorreo"
                    runat="server"
                    TextMode="Email"
                    MaxLength="150"
                    placeholder="Ingrese su correo">
                </asp:TextBox>
            </div>

            <div class="field">
                <label for="txtContrasena">Contraseña</label>

                <asp:TextBox
                    ID="txtContrasena"
                    runat="server"
                    TextMode="Password"
                    placeholder="Ingrese su contraseña">
                </asp:TextBox>
            </div>

            <asp:Button
                ID="btnIniciarSesion"
                runat="server"
                Text="Iniciar sesión"
                CssClass="login-button"
                OnClick="btnIniciarSesion_Click" />

            <asp:Label
                ID="lblMensaje"
                runat="server"
                CssClass="error-message">
            </asp:Label>

        </div>

    </form>
</body>
</html>
