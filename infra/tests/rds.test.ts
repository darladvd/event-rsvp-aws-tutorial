import { execSync } from "node:child_process";
import { DescribeDBInstancesCommand, RDSClient } from "@aws-sdk/client-rds";
import { describe, expect, it } from "vitest";

const tfOutput = JSON.parse(
  execSync("terraform output -json", { cwd: process.cwd(), encoding: "utf8" })
);
const rds = new RDSClient({ region: "us-east-2" });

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
});
