
<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="CatalogoPreguntas.aspx.cs" Inherits="Examen.CapaPresentacion.CatalogoPreguntas" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Administración de preguntas</title>
    <link href="../css/Estilos.css" rel="stylesheet" />
    <script type="text/javascript">
    function marcarRespuestaCorrecta(seleccionada) {
        var radios = document.querySelectorAll(
            'input[type="radio"][id*="rbCorrecta"]'
        );

        radios.forEach(function (radio) {
            if (radio !== seleccionada) {
                radio.checked = false;
            }
        });
    }
</script>
</head>
<body class="pagina-roles">
    <form id="form1" runat="server">

        <main class="contenedor-roles">
            <section class="tarjeta-roles">

                <header class="encabezado-roles">
                    <h1>Administración de preguntas</h1>
                    <p>Registra y administra preguntas junto con sus respuestas.</p>
                </header>

                <div class="formulario-rol">

                    <asp:HiddenField ID="hfIdPregunta" runat="server" />

                    <div class="campo">
                        <label for="txtDescripcion">Descripción de la pregunta</label>
                        <asp:TextBox ID="txtDescripcion" runat="server"
                            TextMode="MultiLine"
                            Rows="3"
                            MaxLength="500"
                            placeholder="Escriba la pregunta">
                        </asp:TextBox>
                    </div>

                    <div class="campo">
                        <label for="ddlActiva">Estado de la pregunta</label>
                        <asp:DropDownList ID="ddlActiva" runat="server">
                            <asp:ListItem Text="Activa" Value="true" />
                            <asp:ListItem Text="Inactiva" Value="false" />
                        </asp:DropDownList>
                    </div>

                    <section class="seccion-respuestas">
                        <h2>Respuestas</h2>
                        <p>Escriba las opciones y marque cuál es la correcta.</p>

                        <asp:Repeater ID="rptRespuestas" runat="server">
                            <ItemTemplate>
                                <div class="campo respuesta-item">

                                    <label>Respuesta <%# Container.ItemIndex + 1 %></label>

                                    <asp:HiddenField ID="hfIdRespuesta"
                                        runat="server"
                                        Value='<%# Eval("IdRespuesta") %>' />

                                    <asp:TextBox ID="txtRespuesta"
                                        runat="server"
                                        MaxLength="500"
                                        Text='<%# Eval("Descripcion") %>'
                                        placeholder="Escriba una respuesta">
                                    </asp:TextBox>

                                    <div class="opciones-respuesta">
                                        <asp:RadioButton ID="rbCorrecta"
                                            runat="server"
                                            GroupName="RespuestaCorrecta"
                                            Checked='<%# Convert.ToBoolean(Eval("Correcta")) %>'
                                            Text="Respuesta correcta"
                                            onclick="marcarRespuestaCorrecta(this)" />
                                        
                                        <asp:CheckBox ID="chkRespuestaActiva"
                                            runat="server"
                                            Checked='<%# Convert.ToBoolean(Eval("Activa")) %>'
                                            Text="Activa" />

                                    </div>
                                </div>
                            </ItemTemplate>
                        </asp:Repeater>

                        <div class="acciones-rol">
                            <asp:Button ID="btnAgregarRespuesta"
                                runat="server"
                                Text="Agregar respuesta"
                                CssClass="boton-roles boton-limpiar"
                                OnClick="btnAgregarRespuesta_Click"
                                CausesValidation="false" />
                        </div>

                    </section>

                    <asp:Label ID="lblMensaje" runat="server"
                        CssClass="mensaje-roles">
                    </asp:Label>

                    <div class="acciones-rol">

                        <asp:Button ID="btnGuardar" runat="server"
                            Text="Guardar pregunta"
                            CssClass="boton-roles boton-guardar"
                            OnClick="btnGuardar_Click" />

                        <asp:Button ID="btnLimpiar" runat="server"
                            Text="Limpiar"
                            CssClass="boton-roles boton-limpiar"
                            OnClick="btnLimpiar_Click"
                            CausesValidation="false" />

                    </div>

                </div>

                <section class="seccion-tabla">
                    <h2>Preguntas registradas</h2>

                    <div class="tabla-roles-contenedor">

                        <asp:GridView ID="gvPreguntas" runat="server"
                            AutoGenerateColumns="False"
                            DataKeyNames="IdPregunta"
                            CssClass="tabla-roles"
                            GridLines="None"
                            Width="100%"
                            HeaderStyle-CssClass="tabla-roles-encabezado"
                            RowStyle-CssClass="tabla-roles-fila"
                            AlternatingRowStyle-CssClass="tabla-roles-fila-alterna"
                            OnSelectedIndexChanged="gvPreguntas_SelectedIndexChanged"
                            OnRowDeleting="gvPreguntas_RowDeleting"
                            OnRowCommand="gvPreguntas_RowCommand">


                            <Columns>
                                <asp:BoundField DataField="IdPregunta"
                                    HeaderText="ID" />

                                <asp:BoundField DataField="Descripcion"
                                    HeaderText="Pregunta" />

                                <asp:CheckBoxField DataField="Activa"
                                    HeaderText="Activa" />

                                <asp:CommandField ShowSelectButton="True"
                                    SelectText="Editar" />

                                <asp:TemplateField HeaderText="Desactivar">
                                    <ItemTemplate>
                                        <asp:LinkButton ID="btnDesactivar"
                                            runat="server"
                                            Text="Desactivar"
                                            CommandName="DesactivarPregunta"
                                            CommandArgument='<%# Eval("IdPregunta") %>'
                                            Visible='<%# Convert.ToBoolean(Eval("Activa")) %>'
                                            OnClientClick="return confirm('¿Está seguro de desactivar esta pregunta?');">
                                        </asp:LinkButton>
                                    </ItemTemplate>
                                </asp:TemplateField>

                                <asp:CommandField ShowDeleteButton="True"
                                    DeleteText="Eliminar" />
                            </Columns>

                        </asp:GridView>

                    </div>
                </section>

                <div class="acciones-volver">
                    <asp:Button ID="btnVolver" runat="server"
                        Text="Volver al inicio"
                        CssClass="boton-roles boton-volver"
                        OnClick="btnVolver_Click"
                        CausesValidation="false" />
                </div>

            </section>
        </main>

    </form>
</body>
</html>
