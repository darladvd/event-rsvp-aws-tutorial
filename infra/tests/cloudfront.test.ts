import { execSync } from "node:child_process";
import { describe, expect, it } from "vitest";

const tfOutput = JSON.parse(
  execSync("terraform output -json", { cwd: process.cwd(), encoding: "utf8" })
);

describe("CloudFront Frontend Distribution", () => {
  it("outputs a valid cloudfront_domain_name", () => {
    const domain: string | undefined = tfOutput.cloudfront_domain_name?.value;
    expect(domain).toMatch(/^[a-z0-9]+\.cloudfront\.net$/);
  });

  it("serves index.html over HTTPS with HTTP 200", async () => {
    const domain: string = tfOutput.cloudfront_domain_name.value;
    const res = await fetch(`https://${domain}/`);
    const html = await res.text();

    expect(res.status).toBe(200);
    expect(res.headers.get("content-type")).toContain("text/html");
    expect(html).toContain("<title>");
  });
});
