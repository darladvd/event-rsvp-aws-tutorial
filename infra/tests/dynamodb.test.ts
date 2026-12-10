import { execSync } from "node:child_process";
import {
  DescribeTableCommand,
  DynamoDBClient,
} from "@aws-sdk/client-dynamodb";
import { describe, expect, it } from "vitest";

const tfOutput = JSON.parse(
  execSync("terraform output -json", { cwd: process.cwd(), encoding: "utf8" })
);
const dynamo = new DynamoDBClient({ region: "us-east-2" });

describe("DynamoDB RSVP Counts Table", () => {
  it("outputs the dynamodb_table_name as event-rsvp-counts", () => {
    const tableName: string | undefined = tfOutput.dynamodb_table_name?.value;
    expect(tableName).toBe("event-rsvp-counts");
  });

  it("provisions an ACTIVE table with pk (S) and sk (S) composite keys", async () => {
    const tableName: string = tfOutput.dynamodb_table_name.value;
    const res = await dynamo.send(
      new DescribeTableCommand({ TableName: tableName })
    );

    expect(res.Table?.TableStatus).toBe("ACTIVE");
    expect(res.Table?.KeySchema).toEqual([
      { AttributeName: "pk", KeyType: "HASH" },
      { AttributeName: "sk", KeyType: "RANGE" },
    ]);
    expect(res.Table?.AttributeDefinitions).toEqual(
      expect.arrayContaining([
        { AttributeName: "pk", AttributeType: "S" },
        { AttributeName: "sk", AttributeType: "S" },
      ])
    );
  });
});

