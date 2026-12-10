import { execSync } from "node:child_process";
import { describe, expect, it } from "vitest";

const tfOutput = JSON.parse(
  execSync("terraform output -json", { cwd: process.cwd(), encoding: "utf8" })
);

describe("API Gateway HTTP API", () => {
  it("outputs a valid api_gateway_url", () => {
    const apiUrl: string | undefined = tfOutput.api_gateway_url?.value;
    expect(apiUrl).toMatch(
      /^https:\/\/[a-z0-9]+\.execute-api\.us-east-2\.amazonaws\.com$/
    );
  });

  it("serves GET /events over HTTPS with CORS headers and 3 events", async () => {
    const apiUrl: string = tfOutput.api_gateway_url.value;
    const origin = `https://${tfOutput.cloudfront_domain_name.value}`;
    const res = await fetch(`${apiUrl}/events`, {
      headers: { Origin: origin },
    });
    const data = await res.json();

    expect(res.status).toBe(200);
    expect(res.headers.get("access-control-allow-origin")).toBe("*");
    expect(data).toHaveLength(3);
  });

  it("serves GET /event/{event_id} and GET /stats/{event_id}", async () => {
    const apiUrl: string = tfOutput.api_gateway_url.value;

    const eventRes = await fetch(`${apiUrl}/event/aws-meetup-manila-2025`);
    const eventData = await eventRes.json();
    expect(eventRes.status).toBe(200);
    expect(eventData.title).toBe("AWS User Group Manila Monthly Meetup 2025");

    const statsRes = await fetch(`${apiUrl}/stats/aws-meetup-manila-2025`);
    const statsData = await statsRes.json();
    expect(statsRes.status).toBe(200);
    expect(statsData).toEqual({ Yes: 0, No: 0 });
  });
});

