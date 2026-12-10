import { execSync } from "node:child_process";
import {
  GetPublicAccessBlockCommand,
  HeadObjectCommand,
  S3Client,
} from "@aws-sdk/client-s3";
import { describe, expect, it } from "vitest";

const tfOutput = JSON.parse(
  execSync("terraform output -json", { cwd: process.cwd(), encoding: "utf8" })
);
const bucketName: string = tfOutput.frontend_bucket_name.value;
const s3 = new S3Client({ region: "us-east-2" });

describe("S3 Frontend Bucket & Static Files", () => {
  it("outputs a valid event-rsvp-frontend bucket name", () => {
    expect(bucketName).toMatch(/^event-rsvp-frontend-[a-f0-9]{8}$/);
  });

  it("blocks all public access on the S3 bucket", async () => {
    const res = await s3.send(
      new GetPublicAccessBlockCommand({ Bucket: bucketName })
    );
    expect(res.PublicAccessBlockConfiguration).toEqual({
      BlockPublicAcls: true,
      IgnorePublicAcls: true,
      BlockPublicPolicy: true,
      RestrictPublicBuckets: true,
    });
  });

  it.each([
    ["index.html", "text/html"],
    ["style.css", "text/css"],
    ["app.js", "application/javascript"],
    ["events.js", "application/javascript"],
    ["utils.js", "application/javascript"],
  ])("stores %s with Content-Type %s", async (key, expectedType) => {
    const head = await s3.send(
      new HeadObjectCommand({ Bucket: bucketName, Key: key })
    );
    expect(head.ContentType).toBe(expectedType);
    expect(head.ContentLength).toBeGreaterThan(0);
  });
});
