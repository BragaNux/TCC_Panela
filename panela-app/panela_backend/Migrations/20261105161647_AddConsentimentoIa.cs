using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Panela.Api.Migrations
{
    /// <inheritdoc />
    public partial class AddConsentimentoIa : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<DateTime>(
                name: "ConsentimentoIaEm",
                table: "Users",
                type: "timestamp with time zone",
                nullable: true);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropColumn(
                name: "ConsentimentoIaEm",
                table: "Users");
        }
    }
}
