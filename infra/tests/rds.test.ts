import { execSync } from "node:child_process";
import { DescribeDBInstancesCommand, RDSClient } from "@aws-sdk/client-rds";
import mysql from "mysql2/promise";
import { describe, expect, it } from "vitest";

const tfOutput = JSON.parse(
  execSync("terraform output -json", { cwd: process.cwd(), encoding: "utf8" })
);
const rds = new RDSClient({ region: "us-east-2" });

function getDbPassword(): string {
  const state = JSON.parse(
    execSync("terraform show -json", { cwd: process.cwd(), encoding: "utf8" })
  );
  const pwResource = state.values.root_module.resources.find(
    (r: { address: string }) => r.address === "random_password.db_password"
  );
  return pwResource.values.result;
}

describe("RDS MySQL Events Database", () => {
  it("outputs rds_endpoint and rds_db_name", () => {
    const endpoint: string | undefined = tfOutput.rds_endpoint?.value;
    const dbName: string | undefined = tfOutput.rds_db_name?.value;

    expect(endpoint).toMatch(/\.rds\.amazonaws\.com:3306$/);
    expect(dbName).toBe("events_db");
  });

  it("provisions an available MySQL instance on port 3306", async () => {
    const identifier: string = tfOutput.rds_identifier.value;
    const res = await rds.send(
      new DescribeDBInstancesCommand({ DBInstanceIdentifier: identifier })
    );
    const db = res.DBInstances?.[0];

    expect(db?.DBInstanceStatus).toBe("available");
    expect(db?.Engine).toBe("mysql");
    expect(db?.Endpoint?.Port).toBe(3306);
  });

  it("contains the 3 seeded events in the events table", async () => {
    const [host, port] = (tfOutput.rds_endpoint.value as string).split(":");
    const conn = await mysql.createConnection({
      host,
      port: Number(port),
      user: "admin",
      password: getDbPassword(),
      database: tfOutput.rds_db_name.value,
    });

    try {
      const [rows] = await conn.query<mysql.RowDataPacket[]>(
        "SELECT event_id FROM events ORDER BY start_at ASC"
      );
      expect(rows.map((r) => r.event_id)).toEqual([
        "aws-meetup-manila-2025",
        "aws-buildercards-tournament-2025",
        "aws-community-day-ph-2025",
      ]);
    } finally {
      await conn.end();
    }
  }, 15_000);
});
