"use strict";
/* Bond Your Agent Promise — injected-wallet frontend.
   No QR login, no pairing codes, no credential collection.
   Every write is a normal wallet-confirmed transaction. */

const cfg = window.BYAP_CONFIG;
const DEPLOYED = /^0x[0-9a-fA-F]{40}$/.test(cfg.CONTRACT_ADDRESS || "");

const BOND_ABI = [
  "function createPromise(address counterparty, uint64 deadline, bytes32 termsHash, string title) payable returns (uint256)",
  "function acceptPromise(uint256 id)",
  "function cancelPromise(uint256 id)",
  "function confirmKept(uint256 id)",
  "function claimBroken(uint256 id)",
  "function withdraw()",
  "function promiseCount() view returns (uint256)",
  "function getPromise(uint256 id) view returns (tuple(address maker, address counterparty, uint128 bond, uint64 deadline, uint8 status, bytes32 termsHash))",
  "function reputationOf(address account) view returns (tuple(uint32 created, uint32 accepted, uint32 kept, uint32 broken))",
  "function distinctAgentCount() view returns (uint256)",
  "function credits(address account) view returns (uint256)",
  "function isAgentIdHolder(address account) view returns (bool)",
  "event PromiseCreated(uint256 indexed id, address indexed maker, address indexed counterparty, uint256 bond, uint64 deadline, bytes32 termsHash, string title)",
];
const REGISTRY_ABI = ["function balanceOf(address owner) view returns (uint256)"];
const STATUS = ["None", "Open", "Active", "Kept", "Broken", "Cancelled"];

const $ = (id) => document.getElementById(id);
let provider, signer, account, bond, registry, loadedPromise = null;

function log(msg) {
  const el = $("log");
  el.textContent = (el.textContent === "Nothing yet." ? "" : el.textContent + "\n") + msg;
}
function short(addr) { return addr.slice(0, 6) + "…" + addr.slice(-4); }

async function refreshCounter() {
  if (!DEPLOYED) { $("distinctCount").textContent = "—"; return; }
  try {
    const read = new ethers.Contract(cfg.CONTRACT_ADDRESS, BOND_ABI,
      new ethers.JsonRpcProvider(cfg.RPC_URL));
    const n = Number(await read.distinctAgentCount());
    $("distinctCount").textContent = String(n);
    $("meterFill").style.width = Math.min(100, (n / 30) * 100) + "%";
    $("meter").setAttribute("aria-valuenow", String(Math.min(n, 30)));
  } catch (e) { log("Counter read failed: " + (e.shortMessage || e.message)); }
}

async function refreshAccount() {
  if (!account) return;
  const held = await registry.balanceOf(account);
  const pill = $("holderPill");
  pill.textContent = held > 0n ? "Agent ID holder ✓" : "No Agent ID on this address";
  pill.className = "pill " + (held > 0n ? "ok" : "bad");
  if (DEPLOYED) {
    const credit = await bond.credits(account);
    $("credit").textContent = ethers.formatEther(credit) + " BNB";
    $("withdrawBtn").disabled = credit === 0n;
  }
  $("createBtn").disabled = !(DEPLOYED && held > 0n);
}

async function connect() {
  if (!window.ethereum) { log("No injected wallet found. Open this page in a wallet browser."); return; }
  provider = new ethers.BrowserProvider(window.ethereum);
  const net = await provider.getNetwork();
  if (Number(net.chainId) !== cfg.CHAIN_ID) {
    try {
      await window.ethereum.request({
        method: "wallet_switchEthereumChain",
        params: [{ chainId: cfg.CHAIN_ID_HEX }],
      });
    } catch (e) { log("Please switch your wallet to BNB Chain (56)."); return; }
    provider = new ethers.BrowserProvider(window.ethereum);
  }
  signer = await provider.getSigner();
  account = await signer.getAddress();
  registry = new ethers.Contract(cfg.AGENT_ID_REGISTRY, REGISTRY_ABI, provider);
  if (DEPLOYED) bond = new ethers.Contract(cfg.CONTRACT_ADDRESS, BOND_ABI, signer);
  $("account").textContent = short(account);
  log("Connected " + account);
  await refreshAccount();
  await refreshCounter();
}

async function send(label, fn) {
  try {
    log(label + " — confirm in your wallet…");
    const tx = await fn();
    log(label + " sent: " + tx.hash);
    const receipt = await tx.wait();
    log(label + " confirmed in block " + receipt.blockNumber + ".");
    await refreshAccount(); await refreshCounter();
    if (loadedPromise !== null) await loadPromise();
    return receipt;
  } catch (e) {
    log(label + " failed: " + (e.shortMessage || e.reason || e.message));
    return null;
  }
}

async function loadPromise() {
  const id = $("promiseId").value;
  if (id === "" || !DEPLOYED) return;
  const read = bond || new ethers.Contract(cfg.CONTRACT_ADDRESS, BOND_ABI,
    new ethers.JsonRpcProvider(cfg.RPC_URL));
  try {
    const p = await read.getPromise(BigInt(id));
    loadedPromise = Number(id);
    const me = (account || "").toLowerCase();
    const isMaker = p.maker.toLowerCase() === me;
    const isCounterparty = p.counterparty.toLowerCase() === me;
    const status = STATUS[Number(p.status)];
    $("promiseView").innerHTML =
      "<p>Status: <strong>" + status + "</strong> · Bond: <strong>" +
      ethers.formatEther(p.bond) + " BNB</strong><br>Maker: <span class='mono'>" + p.maker +
      "</span><br>Counterparty: <span class='mono'>" + p.counterparty +
      "</span><br>Deadline: " + new Date(Number(p.deadline) * 1000).toLocaleString() +
      "<br>Terms hash: <span class='mono'>" + p.termsHash + "</span></p>";
    $("acceptBtn").disabled = !(status === "Open" && isCounterparty);
    $("cancelBtn").disabled = !(status === "Open" && isMaker);
    $("keptBtn").disabled = !(status === "Active" && isCounterparty);
    $("brokenBtn").disabled = !(status === "Active" && isCounterparty &&
      Date.now() / 1000 > Number(p.deadline));
  } catch (e) {
    $("promiseView").textContent = "Could not load promise " + id + ": " +
      (e.shortMessage || e.message);
  }
}

document.addEventListener("DOMContentLoaded", () => {
  if (DEPLOYED) {
    $("deployBanner").hidden = true;
    $("contractAddr").textContent = cfg.CONTRACT_ADDRESS;
  }
  // Default deadline: tomorrow, same time.
  const d = new Date(Date.now() + 24 * 3600 * 1000);
  d.setMinutes(d.getMinutes() - d.getTimezoneOffset());
  $("deadline").value = d.toISOString().slice(0, 16);

  $("connectBtn").addEventListener("click", connect);
  $("withdrawBtn").addEventListener("click", () => send("Withdraw", () => bond.withdraw()));
  $("loadBtn").addEventListener("click", loadPromise);
  $("acceptBtn").addEventListener("click", () =>
    send("Accept", () => bond.acceptPromise(BigInt(loadedPromise))));
  $("keptBtn").addEventListener("click", () =>
    send("Confirm kept", () => bond.confirmKept(BigInt(loadedPromise))));
  $("brokenBtn").addEventListener("click", () =>
    send("Claim broken", () => bond.claimBroken(BigInt(loadedPromise))));
  $("cancelBtn").addEventListener("click", () =>
    send("Cancel", () => bond.cancelPromise(BigInt(loadedPromise))));

  $("createForm").addEventListener("submit", async (ev) => {
    ev.preventDefault();
    const counterparty = $("counterparty").value.trim();
    const title = $("title").value.trim();
    const terms = $("terms").value.trim();
    const bondWei = ethers.parseEther($("bond").value);
    const deadline = Math.floor(new Date($("deadline").value).getTime() / 1000);
    const termsHash = ethers.keccak256(ethers.toUtf8Bytes(terms));
    const receipt = await send("Create promise", () =>
      bond.createPromise(counterparty, deadline, termsHash, title, { value: bondWei }));
    if (receipt) {
      for (const l of receipt.logs) {
        try {
          const parsed = bond.interface.parseLog(l);
          if (parsed && parsed.name === "PromiseCreated") {
            $("promiseId").value = String(parsed.args.id);
            log("Your promise ID is " + parsed.args.id + " — share it with your counterparty.");
            await loadPromise();
          }
        } catch (_) { /* not our event */ }
      }
    }
  });

  $("repBtn").addEventListener("click", async () => {
    const addr = $("repAddr").value.trim();
    if (!DEPLOYED) { $("repView").textContent = "Contract not deployed yet."; return; }
    try {
      const read = new ethers.Contract(cfg.CONTRACT_ADDRESS, BOND_ABI,
        new ethers.JsonRpcProvider(cfg.RPC_URL));
      const [rep, holder] = await Promise.all([
        read.reputationOf(addr), read.isAgentIdHolder(addr)]);
      $("repView").textContent =
        (holder ? "Agent ID holder. " : "Not an Agent ID holder. ") +
        "Created " + rep.created + " · Accepted " + rep.accepted +
        " · Kept " + rep.kept + " · Broken " + rep.broken + ".";
    } catch (e) {
      $("repView").textContent = "Lookup failed: " + (e.shortMessage || e.message);
    }
  });

  refreshCounter();
});
