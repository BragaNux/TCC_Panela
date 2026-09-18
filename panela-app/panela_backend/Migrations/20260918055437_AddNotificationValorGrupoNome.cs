using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Panela.Api.Migrations
{
    /// <inheritdoc />
    public partial class AddNotificationValorGrupoNome : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            // Impacto financeiro na notificação (lacuna nº 3 do handoff do
            // redesign): "sua parte aumentou R$ X em {panela}" sem regex na
            // mensagem. Só duas colunas nulas em Notifications — nenhuma
            // delas é criada pelo SQL ad-hoc de bootstrap em Program.cs, e a
            // tabela em si vem da Initial, então AddColumn direto é seguro
            // tanto num banco zerado quanto num com dados. Revisada à mão:
            // o gerador não incluiu nenhum diff além destas duas colunas.
            migrationBuilder.AddColumn<string>(
                name: "GrupoNome",
                table: "Notifications",
                type: "character varying(200)",
                maxLength: 200,
                nullable: true);

            migrationBuilder.AddColumn<decimal>(
                name: "Valor",
                table: "Notifications",
                type: "numeric(18,2)",
                nullable: true);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropColumn(
                name: "GrupoNome",
                table: "Notifications");

            migrationBuilder.DropColumn(
                name: "Valor",
                table: "Notifications");
        }
    }
}
