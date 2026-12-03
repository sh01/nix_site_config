# Declarative host data shared with all hosts for inter-host communication.
{lib, ...}: let
  inherit (builtins) foldl';
  inherit (lib) lists;
  sites = import ../base/sites.nix {inherit lib;};

  HN = s: [s "${s}.sh.s." "${s}.sh.s" "${s}.vpn.sh.s." "${s}.vpn.sh.s" "${s}.wg.s."];
  hostRecord = {
    hn, idx, hk_ssh ? "ssh-ed25519 _NOKEY", hk_wg ? null, site_name ? null, names ? HN hn, addr_local ? null, addr_global ? null,
    wg_want_peer ? (x: false)
  }: {
    "${hn}" = rec {
      inherit idx names;
      name = hn;
      pub = {
        ssh = hk_ssh;
        wireguard = hk_wg;
      };
      wgWantPeer = wg_want_peer;

      site = if (site_name == null) then null else sites."${site_name}";
      net = if (site == null) then null else (site.net idx);
      addr = (if (site == null) then null else ((site.net idx).addr // {
        global = addr_global;
      })) // (if (addr_local != null) then {local = addr_local;} else {});
    };
  };
  aB = idx: hn: {
    inherit hn idx;
  };
  aNames = n: { names = n; };
  aSSH = k: {hk_ssh = k; };
  aSSHed = k: aSSH ("ssh-ed25519 ${k}");
  aSSHml = k: aSSH ("ssh-mldsa44-ed25519 ${k}");
  aSite = site: {site_name=site;};
  aAddrG = addr: {addr_global = addr;};

  rWgPeers = l: {wg_want_peer = p: (lists.findFirstIndex (x: x == p.name) null l) != null;};
  rWgPeersAll = {wg_want_peer = p: true;};
  
  s = {
    wi = aSite "wi";
    g = aSite "global";
  };

  wgk = k: {
    hk_wg = k;
  };
  peersB = ["bw0" "allison" "kokoro"];

in (foldl' (l: row: let
  args = foldl' (a: b: a // b) {} row;
  hrec = hostRecord args;
in (l // hrec)) {} [
  # wi
  [s.wi (aB 1 "bw0") (aSSHed "AAAAC3NzaC1lZDI1NTE5AAAAICM1FxTZk1oV5gEz70x9q6ahbeScWgg2lTKXStAgn3XM") (aNames ["bw0" "bw0.ulwired-ctl.s."]) (wgk "7pJzA4qLMCBvuljlndZHAWFJUlNwtwbBrgS7KMrml2E=") rWgPeersAll]
  [s.wi (aB 32 "allison") (aSSHed "AAAAC3NzaC1lZDI1NTE5AAAAIGE+YvDLKwJ9SEm4NgYOELl0TWomv3fGSA7fwLjDWI9I") (wgk "FilBW9G65SPZ+l6OSJisCjd2dzztg7eW4n2aWd/1Ln0=")]
  [s.wi (aB 6 "liel") (aSSHed "AAAAC3NzaC1lZDI1NTE5AAAAICM1FxTZk1oV5gEz70x9q6ahbeScWgg2lTKXStAgn3XM") (wgk "4dU8QG6UrGkcRREoiO/LCc2EixlaUMKbbdsjGIrOdg0=") (rWgPeers (peersB ++ ["ika" "yalda" "jibril"]))]
  [s.wi (aB 10 "uiharu") (aSSHed "AAAAC3NzaC1lZDI1NTE5AAAAIC6aMRME0BCal6Fn5HhM3HDeFmOf5Ya9jCi2v4vFB5fX") (wgk "/4OTj3kJk0GyAKXncjuNGjJmIfZhClf2fRiuWN3IUEM=") (rWgPeers peersB)]
  [s.wi (aB 11 "keiko") (aSSHml "AAAAE3NzaC1tbGRzYTQ0LWVkMjU1MTkAAAVAf4sxeRDEM4hU/Er91zoyLVAQ2JtH9pjljZN7cI1TCz+2zSmPDoyIg5f3jrLVTEJh7kfSlGElAYT4gGcFIfyYhAuhZfozHYBEBDzpyXSDjlEfVyzr2dU+7VEK5DjfPyXGNhWhHOM8kn4qT06t6LoUfYJR3dus20Ll1gM06t3b+9ryDAfRVB5dT5FIodMoW9DwE8cAaEuEzU3CynHUzfp8fx+DD/luXdbQ7PrDImGz7vrhIjO2q2Ut7NDjDPWVwssZfEtDZKjyitI6BBmQKXvItlF5WTPlvJW3lPOjyp9aiuITdQkp+av6Fc4PHSj0rZC+j8XoPr8xQwwiCCujIHhcQhN2iHkOrBtbNSAlRWPapROQbfGyfhNONOgkBW3Ehod534ltSeqNCmS8M9gScnZPfCaCdDpSGKoryfH1rWm4/RtT9IzsPhBOjweINhKGIzZwWO4R2T8/yx3G1S7etoSw0MxNPwKAyHdcsdWsUwpAysnbPLnu+HlIwjiELC2XaWLkF3orctky68xPKq4fPzB25wQ/aGbwf5saoDo1XMEDibXTRzsjjEogDD65Pek+I5ZK4hU1eeSklkgodIKmZckc5W6N0umUgV/Gq4PaWV6+0AtRwXMbH+A6FnigKWdAaOB9LBE4BeNr6zDNOUYsK1CoKr3oExM8CoISoJfBUX/E4i6FnVY7DINH46b1S2bPUQccjokSqRR1OT2TZ8xFzzi9uaEqQJxx2PmTaIVyqE0tz9JPQunCfUmjGYYhOXEmPfjyL1Fax5fnuCHsz9ua8E7MTIc+Gjx50S4/7vvHNGm6c9qfD/wI0F+4GXYQDW0v3HrtbSFOh4AfJH5/vgC9qDu/kqnNjtLfHKPo/gZ8j5JUAELiBxcYdCvNKsazfkdpthD1Cwf+bllAciuOhfMiHw14YdMHFNXBT1jCFEc8UT85sg/TFuyt+Eeuy7KYY48o6b81jkdrHh/orwAW1aFuVCXJ52YhyUP6+0Jn47JquxQeloTwSpEvifuRYYj10Tm4Oaf8hMsjGd1jq/xOwnBusvSlw1MSI8Sq4ZcmNeuVvdvhDMugbiYMDebDNffRc3Jp3+5Tj2NvldDt63otnSzH/pvmizgULWVXoAJC9935oQw2EAiM9QsbpJ/nAT9CfBCEzO/yU/D3OKUbhGvK/bJx3B9WNggZiSx7S66pL+xVImfPy5xsdWTQLQoO57J8VbxHfZANVtBIzpi3ERaq7Ix8YkzSqscuDYiIqPCBfNtycwzwhtQopO0YoxYdGH0sdVSpBaw4jriWoKcW2lVV3KEpuw9i8FqDFCDKpT7KmoCMrQM3Ufj4TgCV8ysB43N+9B2pxdfdS5CfxCy3/XVVn75+gO9a1oBFC36i8Ds3/Ep9DUHSp+o6xC54+5MHIIkPpjTcViOZuVxwwLE9tuoi9H23Q/OxoOq6wJUvU45Rgld11OOquXnRv55+6Qd8t3W+XlEWogA6Ze4+b+vaxydsIqJ68K4P8d3yDmSSlgCX0SZJmVar4C+jQ3Llma+D8ZpGqFWKcIXcHIiHi8lTkOKQjW+2mX8hbZUllb9gut32uIFnrQ28nd2WlWxutwMdzhy00Dq1oEnPDIkxUWgJ6nJ09Lgb3h3ZZ3W5onnceAPpoyv7lWYQp122DTg9ehg+NTEQbBmhuc0vdTMZpD0DQCMKrCaIaXOomEWoX7s59u3ECivu/DdPnCTGP5lDcSDr8mPPyuVW4l+xeEWazRKYBHyWLRH3m95ASWyrpXFkBZx10byrOqkL3V39v23UgEohPyGyTRg0cytZ") (wgk "hBmaJ1WKqdq0PaxeiIrfd+Wzkfk+revkXc7bqWvie2I=") (rWgPeers peersB)]
  [s.wi (aB null "nova")]
  [s.wi (aB 70 "jibril") (aSSHed "AAAAC3NzaC1lZDI1NTE5AAAAICfg4VA93VLZAiO+ObZxUEDU8nf089bdI/QMPAeCIjno") (wgk "J3+rkgp9k0bgydu/S1g+UKmg3gkdaS2m86Saajrh+R8=") (rWgPeers (peersB ++ ["liel" "yalda"])) {addr_local="10.17.2.70";}]
  [s.wi (aB 65 "yalda") (aSSHed "AAAAC3NzaC1lZDI1NTE5AAAAIP5W68IOU9/E5wcKML27gd5Z3JpmX5nHAeNX8iiNBG1g") (wgk "jZeP7ghMubj37qm4TbmA6BeJghty89OFvhWkklA19HA=") (rWgPeers (peersB ++ ["liel" "jibril"]))]
  [s.wi (aB null "rune") (aSSHed  "AAAAC3NzaC1lZDI1NTE5AAAAILLzM89Ec/M3/jod75DuPVmeZimXEHiSjM+NpKUnsl/p")]
  [s.wi (aB 71 "kokoro") (aSSHml "AAAAE3NzaC1tbGRzYTQ0LWVkMjU1MTkAAAVA3AdkOmEsh255h7NMfDancuFjoaU/qKgmhAQUh9Y2uADGzVKUTa/Rfwd4ENlq53boVF3UDOmExUVFc9yAourCvu4GBe/fDafZUDjMBJnUBFuqFIyA5+xSWcayWzA2vQL4phtoW32BoHNa578Df6qUJk5sd9lbKW6+ApTr+UsRlJMV5pC1OfsA3JOQvFvVbA1w6Khd4s3OfCZlj6BpKpjIbML0/r8jKGyk1hqTOPS7bVGFu+s6taNEiQHQ/SDJ8QEbO1UqfZpS5+HEYQGak7p+jw+17IWnGxHnwLuZk2DzOR22xu+TrnqrFGQ2dUA3CXIBlPC+CYlPn7q7EBzMuOBL/KRrkI8abhHohTRyovrj3DAJZ4uYh1FdZKzAWMaysMT1TJjYIDi/gJ8ieVXzk4y9hXpX6s5wADzKk9BFiqq/GPyglbEljT38cWAwCg8YflCQWQgsjd1hNaTSLyDqm35D3EXl5m62RbErTdkuDREfAVmaR7lH/oNVYUDbGd5Ts72Bxo388j46uQMI+WRALqqGxP86EMgmIm5684+ehBJpXYX7Kd8i6d4sEDTxQ2/D0/gZMrUdfZGCqFBtWzhoC3vrknra1N3gGHy6FjlcCjbuXz4Ba/oGPZpz2DGoTsoKTaXuQSjuEvPzOyhXD32WrlXlaq4R+kjclrFoCm1Bf2q6F0gFn9kKZffPP8Qlc+NaJ42foS3bls9fkycWUJVAGwXRjvvXInEsY+DJyH7DcJJxMucLhgvJ+k6ZQs0YHuIOSOCnZ0eNRpVwg4eprXaAzjx3sFaCxqVHPSk/VI1dSwAStvuNCZoFb7gmmwppV1zJtPCXjA2eNiY8bdQKd9AumeYKH9KJbBgA3dmxBP31ycbihtNKamx6IebzzGA945yJcLHa4g+zjyt10QELyciXeaGjlsO68eMq0AsV5qObdmRh1C1gQKDaBkaSl8wsP6hrdn98K7fpJ27kM8tc6UBCxUJMFo0r5/zTMITl5GpXSTP82e0r158IwXq5Ihpl7YxB22A5j4fvcPLcKNtzVGD2dM3Z8ttDkj7eeN5ecQsYvZAJlCm2t7Wf46vVw3SjaxD8SV4SjgfgsrXT6npyqTIZwqKiFG7mgf379gcen15JZymgY8/JA/VAtSD5NfStOquQ4XfRAFjR7QQ320aZDmHJu+v9YjIjEIg9C2DoaEguymxOewckrgFYn5ikdsWhlAFyKEhkiJyvW937lesMwanQxBQaONsC394gvLNfOyEsAYQzDCe99JJQyo65b6kPhNxSEC5lyVcJvPRMBubd2nfJV5hj6QHNZv7Qzj91Kego9RqY6B3cz1Asuk604RwVtKZ9kzBSYgc3Gd0x9L71FZGHc9p8p1Wr0LvNuIw5Kpww11XrGGIzawW6YMo3l0ioA7qIrvgDoygJpnaB3BQel0TYjIzvPlG/fuxO+sqEXCzMzR/AFvM819TChjrjakIUfohxUSs4iUA6og2USV5GqSX95K1YvNb5tD0gGj36tulXeLSKsFVMxoO2eZmj7pv7IMdnmSvORl+fFkUPUUBsb91ysI6+gGyA8pqP7ZBjc1dz51afhX9F0wz97bdmjwqcBZN1iNE+z1oh1SzljaeX08vBnOfbdM5ctAqklzCo55JndZcj+Gx9kUdX1fJnqgxDbnfeA6dx7G3IdntMyCuX6NTrUDupnf/5ov0+vsQfAdtFL4Se+8xXG86f3oeHY5bLPZ80S0CQcfaZL50oABrd1zKzid3ZggVeKNA6XK/uDkmVOkar0QqROSdf5L30yXcYp+IGWBEn
") (wgk "2dOCVnHylYrHDaoLbvlIA7HSltx79SwP/9lUMqpv6U4=") (rWgPeers ["bw0" "keiko"])]
  [s.wi (aB null "higurashi")]
  # global
  [s.g (aB 1 "ika") (aSSHed "AAAAC3NzaC1lZDI1NTE5AAAAIOGY7dn1FVGVibtkYwIE+g87mTRG1XE7C8jhAe3mARTv") (wgk "jF4eHAXVdis4fYsYeGTwFquaKDvMh8e5pBYAhUiHXiA=") (aNames [ "ika.r.sh.s" "24.199.109.57"]) (aAddrG "24.199.109.57") (rWgPeers (peersB ++ ["keiko" "liel"]))]
])
