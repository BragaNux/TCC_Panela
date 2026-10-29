using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Panela.Api.Migrations
{
    /// <inheritdoc />
    public partial class AddUserTermosAceite : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<DateTime>(
                name: "TermosAceitosEm",
                table: "Users",
                type: "timestamp with time zone",
                nullable: true);

            migrationBuilder.AddColumn<string>(
                name: "TermosVersao",
                table: "Users",
                type: "character varying(20)",
                maxLength: 20,
                nullable: true);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropColumn(
                name: "TermosAceitosEm",
                table: "Users");

            migrationBuilder.DropColumn(
                name: "TermosVersao",
                table: "Users");
        }
    }
}
