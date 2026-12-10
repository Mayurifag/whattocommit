import http from "k6/http";

http.setResponseCallback(http.expectedStatuses(200));

export const options = {
  thresholds: {
    http_req_failed: [{ threshold: "rate<0.01", abortOnFail: true }],
    http_req_duration: ["p(99)<1000"],
  },
  stages: [2000, 4000, 6000, 8000, 10000, 12000, 14000].map((target) => ({
    duration: "5s",
    target,
  })),
};

export default function () {
  http.get("http://localhost:9321");
}
