import { currentTrainee } from "@/lib/auth";
import { offeredClouds } from "@/lib/meshstack";
import LoginForm from "./components/LoginForm";
import SandboxPanel from "./components/SandboxPanel";

export default async function CoursePage() {
  if (!(await currentTrainee())) return <LoginForm />;

  return (
    <main className="course">
      <article>
        <p className="breadcrumb">Data Engineering on AWS · Module 3 of 8</p>
        <h1>Storing data in Amazon S3</h1>
        <p className="lead">
          Data pipelines start with storage. In this module you learn how Amazon S3 organises data in buckets and
          objects, and you work with a real dataset in your own AWS account.
        </p>

        <h2>What you will learn</h2>
        <ul>
          <li>How buckets, objects and prefixes relate to each other</li>
          <li>How to upload, download and organise data in the AWS Console</li>
          <li>How to query a CSV file in place with Amazon Athena</li>
        </ul>

        <h2>Introduction</h2>
        <p>
          Amazon S3 stores data as <em>objects</em> in <em>buckets</em>. An object is a file plus metadata; its key, such
          as <code>data/sales.csv</code>, looks like a path, but S3 has no real folders. The console shows prefixes as
          folders to make navigation easier.
        </p>
        <p>
          Buckets are private by default. Your lab bucket blocks all public access, and your sandbox account is
          limited to the regions and services this course needs.
        </p>

        <h2>Lab: S3 basics</h2>
        <ol>
          <li>Start your lab environment on the right and open the AWS Console.</li>
          <li>
            Open the lab bucket. Read <code>README.md</code> and download <code>data/sales.csv</code>.
          </li>
          <li>
            Create a folder <code>results/</code> and upload a file with the total revenue per region.
          </li>
          <li>Bonus: query <code>data/sales.csv</code> with Amazon Athena without downloading it.</li>
          <li>When you are done, end the lab. Your sandbox account is deleted with everything in it.</li>
        </ol>
      </article>

      <SandboxPanel lab="s3-basics" clouds={offeredClouds()} />
    </main>
  );
}
