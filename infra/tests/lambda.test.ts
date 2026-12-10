import { execSync } from "node:child_process";
import {
  GetFunctionConfigurationCommand,
  InvokeCommand,
  LambdaClient,
} from "@aws-sdk/client-lambda";
import { describe, expect, it } from "vitest";

const tfOutput = JSON.parse(
  execSync("terraform output -json", { cwd: process.cwd(), encoding: "utf8" })
);
const lambda = new LambdaClient({ region: "us-east-2" });

describe("Backend Lambda Function", () => {
  it("outputs lambda_function_name", () => {
    const fnName: string | undefined = tfOutput.lambda_function_name?.value;
    expect(fnName).toBe("event-rsvp-api");
  });

  it("configures Node.js runtime and database environment variables", async () => {
    const fnName: string = tfOutput.lambda_function_name.value;
    const cfg = await lambda.send(
      new GetFunctionConfigurationCommand({ FunctionName: fnName })
    );

    expect(cfg.State).toBe("Active");
    expect(cfg.Runtime).toMatch(/^nodejs2[02]\.x$/);
    expect(cfg.Environment?.Variables).toMatchObject({
      REGION: "us-east-2",
      DB_USER: "admin",
      DB_NAME: "events_db",
    });
    expect(cfg.Environment?.Variables?.DB_HOST).toMatch(
      /\.rds\.amazonaws\.com$/
    );
  });

  it("returns the 3 seeded events when invoked with GET /events", async () => {
    const fnName: string = tfOutput.lambda_function_name.value;
    const payload = {
      requestContext: { http: { method: "GET", path: "/events" } },
    };

    const res = await lambda.send(
      new InvokeCommand({
        FunctionName: fnName,
        Payload: Buffer.from(JSON.stringify(payload)),
      })
    );

    const parsed = JSON.parse(Buffer.from(res.Payload!).toString("utf8"));
    expect(parsed.statusCode).toBe(200);

    const events = JSON.parse(parsed.body);
    expect(events).toHaveLength(3);
    expect(events[0].event_id).toBe("aws-meetup-manila-2025");
  }, 15_000);
});
