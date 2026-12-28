-- scripts/ai-faction-stage2-blueprints.lua
-- Modular 16x16 Stage-2 expansion blueprint registry for `aom_ai_faction`.

local B2 = {}

B2.TILE_SIZE = 16

B2.MODULES = {
  drone_wing = {
    bp = "0eNrdnO1u2jAYhe/Fv0NlO/5E2pVMFQJqSiZIaBKqdRX3Pqfd6DYhDZ+9k/q2f0qjOI8fqp5jwOmzWO2O6dA37Sjmz6JZd+0g5p+fxdDct8vddKxd7pOYi2Hs+uV9mq23aRjFqRJNe5e+irk6VRfO7rtVd+j6X0/Up9tKpHZsxia9Ml5+eFq0x/0q9flK1WVWJQ7dkEd17QTIV5o5d2Mr8TQ9ivHGZkafHo753MWm2Y2pH6YTh7SexryizpO9PU3z/YOsIXIoIlfifMZvR38+Yem+2zXjNjMfjsv8KDNE2/X7/LRWYt3tD8t+mSeXj356OXCcfmN5fLOfnufFpu/204jl8bEZRNa8KFpDop6fqIFEHT9RC4lafqIOEjUE6eCvJ1vaXAoQmWEuRUiUYS4pCZkyDCalIFOGyaQ0ZEoRTeqt0M8rrkvUV6aX9b8TTQnRRfXvxIKKM7T5qxyEZhjAykOmHBM4QKYcEzhCpgwTWEvIlCKBdUHN1cSvWjWEZphOuoZMGaaTNpApw3TSFjLlmE4OMiVJp4JaVzfnZSIJOkDomgIdIbQmQNcSQisKtALQLpJYawhNYl1DaEmBNgg6UFR/XRCeEv27/kt4rnfLcZvjMc22T3fT9//81rWDlGvOyh5S1pyVA6SsOCtHQLk0t9/HhzISMlUMTRVkKhmaasS0sATfh+n1Kw0bP0bnGgMpc+5cYyFlzp1rHKTMuXONB5R5dm6ATDl2boRMGXaulYgpx861b8BNk3Z3s0Pffcmzzde95Hp+4zd7ro6bTeoXQ/Mtj3byx9clxvUrGBs+Rq/bGlLm3OvWQMqce91aSJlzr1sHKLPsdeshU4a9bgNkyrHXI2LKsdddwQrGf4zOdQpS5ty5TkPKnDvX1ZAy5851BlBm2bnOQqYMO9c5yJRh5zqPmLLs3IJ1lKPdC+IihKbYC+IlhKbYFeEVhKbYFeE1gKbZC+JrCE1ibSA0xV4QbxE0yV4QX5DVxPvjvYfQgfFqxwdI2XNWjpCyY6wcJKRsOSsrSJlieRAK2op4D32oITTnBAsGUuacYMFCyqwTzEHKrBPMQ8okCRauuSty+tiN6j7MEEuIFPdhxoJO1LQpHRWE5pzSUUPKnFM61pAy55SOBlLmnNLRQsoUKR0LOlERJ5iH0KwTLEDKrBMsQsqcE0xJCTlb1s4Kci7PsNs8szFNU3r7N22VeMzDXhDW6WiNtlLr2ml5On0HM5AQ+w==",
    power_buses = 1
  },
  water_extractor = {
    bp = "0eNrlm9+SojoQxt8l17iVkP/WOU9yastCjU7qILoB5uzUlO++AWd0z0iLpvcKL0X4Onzm12ma+E6WZesOwVcNmb8Tv9pXNZn/805qv62KsjtWFTtH5mT14nZ+VZSzQ1nEk48Z8dXa/SRzdvyeEVc1vvHudG3/4W1RtbulC/GE7FOj9qvZi9++zA7B1XUb3OzgD45k5LCv4+X7qosXJWda0m8yI29kLpT5Jo/H7Eo1x6naYVWOUtV0WFXgVNmwqsSp5sOqCqfKh1U1TlUMqxqcqhxWtThVNazKKE5WA7I4ujRAF8PhpQG8GI4vA/DFcIAZADCGI8wAhDEcYgZAjKUwJuxYnmUGJQuONoUyYUZXhQtlXxasm3J94s7I2ge3Op0S73rnQ9hHzSa0LiNxZWzCvlws3Uvx6rvj72Tlw6r1zcJVxbJ06/OpH4fjJetzxI0PdbO4LKvN26Eb5aZs/ZqcB/1f0cTbOPbh6qYb9zyXlHafd4ciFE0XmPxF4r2TOFbfa/iVm+1c2fhqSz4PL360RRmdiV9X+7CLMYfcYmluya9uiadwK09yq88uT+EPRyENZYo8JbkLPZopLsl9U9TNzFe1C51dN9X6qulWohiKdMn3wf1oXR2jzOIMqpuRWLyP9XHNYuPLeGHdnVifgp+q7c8yPCPnM/539CN0/FljuKvf8ctc+Ls/0HYzRcZ54neHfYihw37XXVK0r74mx+9dxX8eVvxusWw3mz5yb8GQBzrJbZ3gtkl020zIbZvktr1KVENPSBSFI0Q5T6ljhRqjnOcPOKEwlHP+0LxTU6SciyS3EyjnMtHtCVHOVZLb91GuUTiClCc9TMhRyu0jlZl88qpf0DS3rqr+rknwBHaxJLuepuwXOYppKFWIpKcJMZYqxK2niTo6U2zdLHr27215qG8mJGrUoBkpLSPBR83QOFmgyyduZfk2LqJhG+J6uL4jBNhRt38uBL9aBYaa7RRlFdTBlgwlCzVEZY6Thd44cJws0BCVAicLQCOTWMzHoJEKJwtAIzV2Rudj0Ejz50LcB41FWQVBoyhKFoJGMZwsAI3KcbLQezqOkwWgUUkssjFolMQsu+zL49vvneehYAp1D6A1Savl6ItsZR6pL+nNh5cp1pfKpvkz9JJiiv5omuTPx/PJJB1hKFAh/nVKIuejL1g1v7+Nc1EbaFEOaYtH2mS/qU+oKallkr/6Ln9Vor8TakNqneQvUAZrg4IMZDelEuWj2w0MfeDezWPsGvbQ3DJTZNfkSf7exa7hif5OiF0jkvwF2DUSBRnErkkp5/noBgCjH6ibLnJPU3cbk+bP4GuCSRpkkwyacOFtKYpUKAHYlHqej+4NsDlKFhxtSmOGj77jtAInC+RsK1GyUKvRKpws0EuzGicL9NKswclCM8HiZAW0k5zidCWky3C64M73HKcLbX2nONLAve8Uhxq4+Z3iWAN3v1McbOD2d4qjDdz/TnG4nRJvrHV947r69/IPpoy8xnK3v0qq3EoR17o85yqnx+MvkpZ5Ug==",
    power_buses = 1
  },
  compute_array = {
    bp = "0eNq9m+9uozoQxd+Fz2Tl8X/nVa5WKzbxbZAakgVS3arKuy9p97bRLecaD9BPVQr5eQw+nvHp9KX4+XiJ57Zu+mL7UtS7U9MV279eiq5+aKrH2++a6hiLbbE7Hc+XPm6qtq2ei2tZ1M0+/lNs6fq9LGLT130d3776+uH5R3M5/oztcEP5L+Lvqus3ddPFth8ulMX51A3fOjW3UQbSxpH8ZsriudhqH76Z67X8BJPvsHPVdfVT3Jzb01O9j+1md4hd///UIMap6p1a7Z+qZhf3m0Os+s25PscEkcaJmjPpYMdhZt6k3TjVskL0A6ws9nUbd2+3+BG0K8dXzSj6zwt3/wXfrgwfbq9gWxzipa27vt5t9lVfdfE257eLP35dqsdh8OGm5tQehzU7EpDPDyjoNQMK2QEZIdYMiMR7RN3AONQPh2GVxa67tHFzGaTePrSn4SfWBKW0S5QrM0rJjORiUQc5ZWWTWm5AoHbSyw0xSa1kct+LeH/VaA6WjwTbFTk+0gOk5yPRGg9sJEpOUvCRQDaS+EgJkJKPVACp+EgNkJqPNADJVw/aASRfPSjZS756AlCP5KsnoOqOrZ637DhW2gk+EqhH0cwNWoTUNqJy1fSBRJpXarGop6VKpZcbEAhFmeWGmJQqlZ1et4mAKlu9XNmmXH5AnyvbJQPy2QGNVLZLBhSmn3OETwlTC8ZZ7AOLcrzOTch3SHQClZx5vyqtLI51254GSN9e4hhbzXsKIElpzQr5s3LTEzAZI7nkorCcx+GSiyI3Z98h0aLwnHmj7VeHefMGy8AIVpCTNnBDGduT+wprwsj8iNb1JozKjmhlc8LMLiVsSsMmt4z/QCKxGbtY1NMqLuOWGxBZkX65IaYJNvdIIEzKnLCCj0ReKvGR4HhlJR8J1rhVbCTKUVbzkUA21vCRwJywlo8E5oR1fCQwJ6znI4E5YfnqQTuA46sHJXzHVw8yJxxfPciccGz1QHPCaT4SqMfNPhLr1DbistWkU5p3brGop6VK55cbEAklLDfEpFTpRUbdpr/AnPCUH9Cq5oSX2QGta054lXHUUSlhes05j6lUjvfZCVml9O4tZ97TzAnv5j0FkKS8Z4XMMCd8dtKWqZI3CD4SPI9AfCRI2kHykUASQbGRSA5B85FADsHwkaDkDZaPBCVvcHwkKHmD5yNByRv46oF/kRd8+aDthARfP6joJcEXEKp6SbAVBMteEprPRJ0gIsfSTfeqCJanS6nNg0S2iNJNMMJzpo5Xe5g3dbTiSbDCnNbDQjm1Jn2FsUsk80Na19klUtkhrd13NrvdSaSbcrI7nESyhYbILhb3xNYzcsuNiLRPfrkxJgo3M1/bEJLdZ7ktU/dMtHvl9kzdM1G+zm2aumeitZ7bNXXHhEkrt23qngk7Nw2fKRHT8pkKMR2fqRHT85kGMfk6gruB4usIVgGKryNY9yq+jmDdq9g6wnWv0nwm0tHcHigbkk0vpLJ1lWxPIeUWi3tq67ZfbkSomLDcGNPyp57u+trbcXt115c05Ue0qu1LWmZHtK7vS3q68WtDsgGJNMP5vePCxK+zk3SyBYm05Ux9mvdL2s17EChrZTRO3eOS7u/3sqj7eBywH/+HVxZPse1ebzdWBqOlEVIqK8X1+huUUQ5G",
    power_buses = 1
  },
  radiator_manifold = {
    bp = "0eNq92NtO4zAQBuB3mWsHecaxc3iVFUKmMYtR4nTTtAJVeXfcAgJpMcaOlMtU9pepNX+nyRnu+6PZT9bN0J7B7kZ3gPbPGQ72r9P95TOnBwMtTLqzerYnU8yPZhp0Xwza2Yex72BhYF1nnqHF5ZaBcbOdrXlzrhcvd+443JvJL2Afnu5O2u1MVzwaPRd7uzfAYD8e/NbRXe7ruaLi8kYyeIFWcnEjl4X9J1KqWMZEkSqKmFiyX5ziz7LyMoPOTmb3tgT9F/cXl5q+stdKJ/P0vuxjzd2/o+59SX6tGy/3hW/KlKvLRNygTLW+zC1Os0ptI4q1UZ0qYkxsUkUeE5GnkappoiSmknWUpLwe+kpv0UMoVte5SSSxXF/nJucpU1upiraSSiVVlKxSyeiUxDqVjI5JbFLJ6JwknttG2w5KwtV1bhJLovV1bnKeIrWVorOSylQyOiwp+ccjOi1J5ZNlgKzySRkg63xSBcgmn6wCf9t5PlkHSMwnmwBJ2STyACnySQyQZT5JATI/PRh6UMtPDwbSI/LTg4H0iPz0YCA9Ij89GEhPmZ8evKbHP/jb2Qx+/+cbBQYnMx2uu6SiRpYkOZFQxJflFXLmXh8=",
    power_buses = 1
  },
  orbital_research = {
    bp = "0eNrdmdGO4iAUht+F63YCFGhrsk+ymRisuJLY1qGtWWN896V1HbOzHAnHu7kyYvn6B85/OBwvZHOYzNHZbiSrC7FN3w1k9fNCBvur04d5rNOtISvSu40d9SF3ZjDaNfv8oDe902PvzuSaEdttzW+yYtf3jJhutKM1N9Dy5bzupnZjnH8guwP19qS7xmzzvdFjfrRHQzJy7Ac/te/mF3tcXjL+JjNyJiuhqjd5vWb/ETmeWIeJBZpY0jBR4IksTJR4Ig8TFZ5YhIklnijCxApPlGFijSeqMJFRPLIEkHjXlIBrGN42JWAbhvdNBfiG4Y1TAcZheOdUgHMY3joVYB2W7B0Wy5OsQiNBlcnuodFsTtFISCVPdQ+toyo5GgmqfLjn2VEbZN8Te5ArXuVWNMhN9RGtoquq0EhwVVN9RMuoyoePnPmYzDAalzd7//mct5xA2X3OemcPfuIwPziYZp5zq5fuhVRGPp/4Z/Tvq/dmcnYYbZNv9agHM7/8Y9IHr9T/2vWu9dVbRpq+Pepli/3oj2Vgmku92Wa2PfbOC3F9O0/R08kO5Po+V3CfIv1v68202y06RjeZ4Io80sBOD2Nuu8E4Lz2yHmpZj9Y6N6tb4IFajKI3EIqJIjkfqFhMFDxhBdSXiNhadwuApb6JrUeRFH3qy2p/w+grBHo7wQhJzm0yGiEKjQRVJuc2EVVZoZGgytQagRYxlYImuK14xW2CJbmt+P5uExy9nVCEiNR7A432BIRI2jf+/c9oIRM8w9POaKHQGwjGRHJui95/RIVGgiprdG3NntXskr7KDdfsMrnyid7XJEcjoVWViflA1dH7mhRoJKhSpiKj9x+p0EhQZZmKjN5/ZIVHAp0jWaORUMdVUTwS6BwphkdCPVeORwI7rgo8Eui6KoFHAm1XJfFIoO+qFB4J9F0V3j1Q31Xh3QP1XRXePVDftcS7B+q7lnj3QH3XEu+eW770VZQdzVxZPf4Fy8jJF1LLLKl4LQWXlPNCcX+i/gFiUMqe",
    power_buses = 0 -- Each of the 4 swapped `aom-ai-orbital-lab`s attaches its own 64 MW bus (256 MW total)
  },
  mining_array = {
    bp = "0eNqdlN1ugzAMhd/F16EigdCWV5mmih+vswQJCwGtqnj3BZDabqOi4TKR/Z1jHyVXyKsOG0PKQnoFKrRqIX27QktnlVXjncpqhBRyOgc1KVLnoDRUVTAwIFXiN6R8eGeAypIlnLunw+WkujpH4wrYUwqDRreuUatRy8GCveA7yeACqQzlTjqZkgwWc8lhYP/o4kbPXFWPQWN0TyWaoPjE1q5IHJzEAjTaaJnzyXJNxmiHsabDBXp8t1z2mSqwDIzOdaPNil2eTHiDX50b7fRBlUXTjoXtvKJ5//dglmaTXrONkj5xJP5xPEg8iWO/0fJrcRy20pO/C4lXtY4b1hP9ElyA8tBvgtAvUs43mA7XMuVio+nXQuWR3yN74Ps/MvcBksV6HOX2nzLoXdskIRNxlLGQoRBRIsJh+AF+Bchi",
    power_buses = 1
  },
  accumulator_array = {
    bp = "0eNql1N1qwyAUwPF3OdcGooku8VVGGTY9dEJigh9jJeTdZ9uLXsyFkXOp6A/9g65wHhMu3roIegU7zC6Afl8h2Ksz433OmQlBw5LGgNXFhuHT+CtWZhjSlEYTZw8bA+su+A2abycG6KKNFp/QY3D7cGk6o88L2H9ABsscsjG7+wmyW6m+YXADLWu1bewXK6gsr0tsQ2bbEtuS2a7EyqNs1++1VVS23PaNzBbbdmS22LY/zMq9trymuuW4nJPdYl0uyG4xLz/80jq+27elun/0lWS33FeR3dw3/8E24pSR1+/O4At9eOyQSvSyFbIWolEi3+8HYI8G7g==",
    power_buses = 1
  },
  dataset_array = {
    -- Default blueprint is configured for `curated-training-dataset` with a 64-item shutoff.
    -- Water connects N/S; heat pipes connect N/S/E/W. Retargetable to inference/synthetic in Lua.
    bp = "0eNrtW+tuqzgQfhd+w8o2xpfo7JNUVUQTp7GUkBwD2VNVefcdSJqkDS7YJlqtyq+6wXxz8Vxsz/AevWxqtTe6qKLZe6QXu6KMZk/vUalfi3zT/FbkWxXNosVuu68rleTG5G/RMY50sVR/ohk+PseRKipdaXV6tf3nbV7U2xdlYEL8AWHU71qVlTLJYg1/ozja70p4b1c0dAAryYj4K4ujNxhiAUMgc35pvtIbeLNsZpZq0bx0ovbBRhxdZnz69Uy73G30MimrHEQoq53JX1WyzSuj/wAbv+t8AyzDtGJntiB23Iqbmxxmwq9/tz/UjY4ICL7d7wwwZHbb5o28PugSFHIhSi5E16o2uqz0IlnmVV6qyo0WtdF6bnR+UQw8m7/Uq1Ure2VqdWyY+bIKV6by5SEvFmqZrFVeJXu9V30LkcFCdECmvguLnRYWpO0gTj2Jcz4C8exCfJWXVaKLUhmA6STNvxr0UpsTJYAnHeDMdaV470pxP37xIH6FF/h5HfrApQM4u3J+At9qYxqfan3iHhujC/g+L0t9UMne7A56+a0p3VBhLRUImZXZbeYvap0fdEPvPVpos6h1NYdny/b9uSryl41aRrNVvik7PRRj14VnvQuPiZ/+0CD9pWH643Jc/VEvWfmdV4ou8KvLf06EneAfapT3Nv69vBcpG5XH92po5q60gcB1zc/V275h66BNVbfp5CPjtTMSdVDmrVrr4jU6KRtyYJNcGP2SeH5FxzYwLnSLt6jhAZhgZXJdwNs3Kew0Z36Xybr0xnz0Ria9cQ+9cTbpTdzws0jW+nUNQUmVZW1UUkNSN68GNldLe1DNPmeRLhrSNVBnvYGaoBH5pkMiGsEjUkQWqch4NIbFaZK6rg29UJA2Kag/ZpsCujCzAExhwWQBmBZbJzwAk1kwRQCmzX9kACa1nG9QAGZqwcQBmMSCSQIwsQUzwI9s0SAN8CNu8aM0wI+4xY/SAD/iFj9KA/yIW/woDfAjbjvTy9CInfbGFOrsV2mv/1M8It+D8iclI1K0eAxNx6MxLH9S6rDvTK3nHPrDtp0081Eb+fFqYx5quz/l/Di1udznkf54LHzuccij7sGo81aO9KaHDPlpzBKXMxymsZFvvjLiJV1HRui988tSB1L489Hqs892gbtd6uOpVPSQUlHmvKfG/Q7IvOymPUb9v2L9I01rRMtpzKIu1dVXbA7PfX1yjCpfJrzM5r641BlupKdo7eEpVDSGnKijr7F0CnajBDuGHSwMOddyna9mUG8oZamn4ZyDqeOu4z/cNE8G3mHgnSZB/Yx4WIGfZZ4GN0qvBWNesp1jdK9sDkcpLB0bDJjPweqWyrgHK+Z6sLplxdZZgvz0N6jBgOMw/Y18zOLES9ZhF288HX4V0hQgpwaDs96oj96mBgOeeehtajCYcRZ4JY9F74Ucdy0W4f5mTS5G5HtQgYTLESlaLuIEGo/GsDgtXAu4mPc2GAjij2lrMBBpAKalMCpoAKbF1kUWgGkpjAoWgGnxH8EDMC0NBkIEYFoaDIQMwLQ0GEgUgGlpMJABfmSLBjLAj2wNBjLAj2wNBjLAj2wNBjLAj2wNBjLAj2wNBpKHRmzWG1Oks1/1d1JLOSLfg/InRmhEkhaXwQiPR2RgKzUiDltPNvUYXPSW+uiNTHqjHnqbugwwcvjMCQ9om0bM5zone9j3Nsh5S9ffx42R8FOaNT7LMKWN/ZENRl7y+fQaYOxQm8H0m9oM7UR33i32tyFjnPqxjIexTL3Qh5VDMXa658fp1H7xkIokxs7b7nSAYXLfxR2jjo9vvstxI+9RQwKN/wOm3jx4gnBFYjBs8hw/gW/CmN2MeTumFMZUnMYwNc7wacyuYwaPY562Y46bMb0Zn/FhYwug6EwBtSQgfp/+o5f/gD9dqcZKrt/exxHk+rLVQcaIzCjJECEpI+h4/BdoDRuQ",
    power_buses = 2
  },
  cybernetics_array = {
    -- Wildcard tile (no pipe/heat connections); defaults to `ai-agent-1`.
    bp = "0eNrtm99umzAUxt/F11Bh4z8QbU8yVchJnNRaAqltukVV3n2GpGmXZqs54SIg7hLLfMccn59t+MQrmm9qtTO6dGj2ivSiKi2a/XhFVq9LuWnaSrlVaIYW+7kypXJ6YeOVXOiNdnt0iJAul+o3muHDY4RU6bTT6qjQ/tkXZb31F/oO0X+VIrSrrL+4KpuYXjCmIonQ3v/AWe7j+JE5U22KuXqSL7oyTTffVqqFK1xVbKq1tl6y8MK/KvMTzZypVYTO7b7v8qy/0sa64tM9Sh3LtR93jNExonWySQwmWfN3u5NGuiY0+oYOvodRC727uPCttXiuZXtnM1RWZuvjHKJPSSE3JIWNNSnpDUnBY00KhSdFiLEmhZ2TMq9XK2XixZOy7loyuHhgp3TkyQNrgz/XvnOx0hunjG16Wp8M/bYAvq9rhyuR+TnySScweJZ3Ch6hc4+/Wk+xS1UbuYnntY39Aq7MaUL9GD5l72ICvrcNdTM7vrL0dlcZPxpTbZsrZP2ibZvvU8QPy9SxjDbt7Uprfb9OwcjXwT7g7+/OqWXsjNSlLtfxUjppVcf7w0nyr6CP1ydXnEewktb51FplfHa/mtqsndqlNseZbOr+ingGExeX4vSKdg7hIeM98IATKBBsAuLugcAYVrQ0iAhMYOppCBI4BTFB+mCCQpnAExP3zwSDVW0SxgQHqYs8iAkBYUJkfTCRAZkQYmLi/pnIYVXLg5ggCUydhTBBumxx/PJh4itxAhLP8rC8dNji+OVx9TacSbctjl+eZyec7xlnwmBly4OY4DBxFsaEADFB+2AigzKRTkzcPxM5rGxJCBNpAhPHQUykGMREH6/LUgJkQkzvy+6fiTQFla3IgpigMHERxgSDMCH6eGWWcigT0yuzATAhOhs2nI7e70yzG7IyXsMzvyEr43U8E3hWxmt50g6HONyv50m7HeLwZHoOacOiXQ5xuKvrSSlMPcj2pAzCRC++J+VQJqZD3ACYELCqDfM9aQZTD/I9aQ5iog/fkyVQJibf8/6ZYBhWtWG+JyMg9TDfk6UQJnrxPRkFMjH5nkNggsGqNsz3ZBymHuR7si5bXNLR92QZSDzQ92QdtrikX9+Td9viksn3HBLOHMPKNsj35AQmHuZ78hTERB++J6dQJibfcwBMMFjZBvmenMPEw3xPLkBM9PKZQAZkYvI9h8BEDirbMN9TJDDxMN9TYAgTvfiegkCZmF6ZDeDbme5f7zVPCSP3PQW9ISuj9T0FuyEro/U9BYdnZSy+56NfdZxqlpv3z9Mj9OIX83ZYjJOcUcISQlJOksPhD3hmDcQ=",
    power_buses = 1
  },
  ion_beam_gen = {
    -- Outputs `ion-beam` along the full North edge; stack EM tiles directly North (gx, gy - 1 / -2).
    bp = "0eNrdmdtuozAQht/F11DhIxBpn2RVRQ51Ums5pDZ0W1V59zXkANvi2Jjuzd4lxHyesf9/GJMPsCs7cVSybsHmA8iiqTXY/PwAWh5qXvbXal4JsAFcFfG+UzUvBDhFQNZP4g1s4CmaGStKUbSqqfihFq0s4mPJDX+8C50eIyDqVrZSnKcbvrxv667aCWWw0RW1L7kSsW558QtE4Nhoc09T93MZTkxJ+kAj8G4+wpQ9UDPFk1Rm8mEMRH10n9DIG81GtJnlNMPCN5Y2WT7Lw3N8VELrznCP8ihcWDaPJSEh0s/ZZzNkeiObLdEVj5+6op0l0xs5syTPQliWjNMQFp1nZdGcZB0s9GX1ImA+93t4i0lXomxlfQDXn7YvHS/N1GZI3ajKWGAmnDxEI2NkaT6fJUxWcjML19961OkPiFYGaZELxCFBejkEEm8p4hs6Tyxxjn67lMTyXUt9qYf3mcOafipnEaikUo0ht6oTE4X+5q1Q8XSOZSKFLLpfu2djvZons1vHXIh3glexeGsVPw9YFpl/aUDu/chC9IicJQfm3nqcwIiPHlHinT905o9gSP7QmT/yf6jCpfmPVi+eRSULXt6R5IQOB/ooxELEQfUbkXVrZiu0iK7kWmou8n8uJ27BpN4bmzgf8ijIfYlbfaP7lHjphO5roRGLdmV9UeDlpu1eluZO3Y/UZ0mee9NrqxuB24i/rl7mlkOX8UVSESia6sgVb/u6DX4MF7q+3abG2rI6NspMbQpufwvvXk3pPj32/fEtLPPbdtft98PMfeGfbUXHOrHnuo1lrYUywbqWAFs6W7hur2xtC0YruRY3YbySa+vwvdsBnDvdhKmvmyYwm5swC8h4yrW4CadL3DQF/k9uyvzdNF0Cm5vydXtlcxNJVnItbiJwJdfiJoK83ZQ53URCLD/h2gxAvI/fU5hXM0PogmZmSv+uZoawdWtmFUy6kmsTTOYtmNQtmCAXpk7B0MRbMOlCwVC4/FzWF3DbucxyfFx9SqP+xmbOfaJ44akZszunZvKNx2Tq3w0Q5/szSkNglm6AshCYTdCp7yu0KezfvUKjIQeHSWi2xyfNV3It1ZD5FwTiLIEMrgzSohiGQoL0eofGvF/PYezOP+T8PeXa8qchQfrlz7zR6M7fF6TvW2Ur+l52/JcmAq+mdR0GUIZyShBNEMIMJafTH/ZoTlw=",
    power_buses = 2
  },
  hallucination_scrubbing = {
    -- N-S ion-beam pass-through duct; defaults to `hallucination-scrubbing`, retargetable to `storage-matrix-reformatting`.
    bp = "0eNrVmdtuozAQht/F11DhIxBpn2RVVQ5xW2s5pAairSrefU3aJM3Gs6FDuhLKTYLsb2Z+eyZj80bWZW+2ztYdWb0RWzR1S1Y/30hrn2pdjs9qXRmyIqY0ReeaSj/VprNFvC21nzNExNYb85us6HAfEVN3trPmHbH/8fpQ99XaOD8gOqB00dmdibeu2dmNcXHxbNqORGTbtH52U49WPTEWaXInI/LqvzIm7+QwRBdUdqQ689J7zlSe8LzoMOnh0ZZ+ZjuObH2c9iDDIbiIHEecPf2w/azLsi9srTuziTe6060ZHXjpdemd9QPqxlVezogUTbXVTneN95382D/oR+1TL2S1bZx3xYs8ztD9zrZkuPefQNwcGzdfdtxi3i5i4V0kZ1FpGqYq5BpRtew1SrFxy2XHnc3bRSK8i/Ijdd2Xv2Jbt8b5qEM0lZ/Xy4hsrHuXzmdOgE2TI/xRt91kuPgbTlmITnF0Po3OcMKwScJwFHxfCa7DBUqXj7JwVReJo8tpdIUTRkwS5lQ5wu1GyEh6WFh1bsBnY2WdG5O6c70Z60pht+eVwQ+M28L167Wtn8hhyMNFjQj5ms3xlQ039yef4Q/N/qt2LJnjq7i5duxUqLz9ttLxpi/CXohTIQH+9RnDwBQA4xgY1CsLDAz4W2ISA+MATGFgQDPHUgyMArAMA0sAWI6A0TwM4wkGlgEwTAZAfS/HZAAFMoBjMoACGcAxGQA1ZhyTARTIAI7JAApkAJ+eAfxqPeMZBgatZo6BAaspEgwMWE1BMTBgNQXDwIDVFBwDA+qZEBgYUM+ERMCgeiYUBgbUM4HJAKieCUwGQPVMYDIAqmcSkwFQPZOYDIDqmcRkAFTPJEf0ixQ+F9y2e5RijnfjSeA7e20pZ3gXOBfc2Ds1xzvx3dql0w+7MvvH3ct4V/HZ0ZCtbPqx/bOty4P1dVM5zhT/uimV4BRkCAUVRdm6vLOZYouhJLy8wpkgIceZkghTAqegwCiIuHOX6dWeUH3p0v0zcOEvhFSKDXzhb4RUNm8jAT2HymdhoV4yTZDLtPiXQhQb+MLfCqVs3kbad+v33mhnRmun9/UR2fkw99OkYrkUTCY+mxVLhuEPiClg2w==",
    power_buses = 1
  },
  robotics_array = {
    -- High-capacity charging + massive unfiltered yellow storage sink for active-provider outputs.
    bp = "0eNqt2ttu2kAYBOB32esl2vOBV6miyMA2tQQ2sU3UCPnduySKuOhB3cncAbL5QDP6tfziKnbHSzlP/bCI7VX0+3GYxfbbVcz989Adb68N3amIregOr92wL4fNNO7G8zgtYpWiHw7lp9jq9VGKMiz90peP29+fvD0Nl9OuTPUC+fk28zJO3XPZ7H+UeRFSnMe53jUON6m+08Zl9eCleKsPjbIPviJTebnUi5++98elTPPtyrnsbzd9WPcPsa7yN9pgtCHQFqM1gXYYrQi0/386ZW7WAaMZWUeMZmSdMJqRdZZ/Hw9/4tOdjwReq4avnrhd0xqzGWXTBrMZbdMWsxl10w7tm86B4bfMtkjuW8BsSt8iZlP6ljCb0rfcYAfyuUVhNiNvozGbkbcxmM3I27TMNk/O22E2JW+P2ZS8A2ZT8m6Za46cd8JsSt4Zsxl5W4XZjLxty1yz3LytwWzKD1GL2ZS8HWZT8r7PtX8eE+0nmr5Ohiaynku/TrZMMUNudcJsSqszZlP2KwqzGa12LVNMc/N2BrMZeTuL2ZS8HWZT8m45nZG3py5gNiXviNmUvBNmU/JumGuRvEH1CrMZeXuN2Yy8vcFsysK8Ya5F8hbTO8ym5O0xm5J3wGxK3rFtixkjd2vuG2ZbJG8xfcZsRt+CwmxG34LGbEbfgkH7xtmah5b5Rt6iBofZlL55zKb0LWA2pW8N57ZI3qKGhNmUvDNmM/KOCrPb836Uol/KqUL3f45I8Vpvezd8MNk745UxNhi1rr8AO5pzMQ==",
    power_buses = 2
  }
}

-- Attaches `bus_count` hidden 64 MW `aom-ai-power-bus` entities plus 1 invisible pole.
function B2.attach_power_buses(surface, force, pos, bus_count)
  local created = {}
  if not (surface and surface.valid and force and force.valid and pos) then
    return created
  end

  local count = bus_count or 1
  for _ = 1, count do
    local bus = surface.create_entity({
      name = "aom-ai-power-bus",
      position = pos,
      force = force,
      raise_built = false
    })
    if bus and bus.valid then
      bus.destructible = false
      table.insert(created, bus)
    end
  end

  local pole = surface.create_entity({
    name = "aom-ai-power-pole",
    position = pos,
    force = force,
    raise_built = false
  })
  if pole and pole.valid then
    pole.destructible = false
    table.insert(created, pole)
  end

  return created
end

-- Stamps a named Stage-2 module as `aom_ai_faction` ghosts at `center` and returns:
--   ghosts (LuaEntity[]), needed_items ({ [item_name] = count })
function B2.stamp_module(surface, force, module_key, center, direction)
  local mod_def = B2.MODULES[module_key]
  if not (mod_def and mod_def.bp and mod_def.bp ~= "") then
    return {}, {}
  end

  local inv = game.create_inventory(1)
  local stack = inv[1]
  local status = stack.import_stack(mod_def.bp)
  if not (status and status >= 0 and stack.valid_for_read and stack.is_blueprint) then
    inv.destroy()
    return {}, {}
  end

  local ghosts = stack.build_blueprint({
    surface     = surface,
    force       = force,
    position    = center,
    direction   = direction or defines.direction.north,
    build_mode  = defines.build_mode.forced,
    raise_built = true
  }) or {}

  inv.destroy()

  local needed_items = {}
  for _, g in ipairs(ghosts) do
    if g and g.valid and g.name == "entity-ghost" then
      local proto = g.ghost_prototype
      if proto and proto.items_to_place_this then
        local first = proto.items_to_place_this[1]
        if first and first.name then
          needed_items[first.name] = (needed_items[first.name] or 0) + (first.count or 1)
        end
      end
    end
  end

  return ghosts, needed_items
end

local function swap_condition_signal(cb, prop_name, old_name, new_name)
  if not (cb and cb.valid and old_name and new_name and old_name ~= new_name) then return end
  local ok, cond = pcall(function() return cb[prop_name] end)
  if ok and cond and cond.first_signal and cond.first_signal.name == old_name then
    local updated = {
      comparator    = cond.comparator,
      first_signal  = { type = cond.first_signal.type or "item", name = new_name },
      second_signal = cond.second_signal,
      constant      = cond.constant
    }
    pcall(function() cb[prop_name] = updated end)
  end
end

-- Retargets a completed 16x16 tile's machines, requester chests, and 64-item shutoff
-- circuit/logistic conditions in place so one blueprint can serve multiple roles:
--   cfg = {
--     recipe              = "storage-matrix-reformatting" | "unverified-inference-dataset" | ...,
--     request_slots       = { { item = "...", count = 50 } },
--     replace_signal_from = "curated-training-dataset",
--     replace_signal_to   = "unverified-inference-dataset"
--   }
function B2.retarget_tile_entities(surface, force_name, center, cfg)
  if not (surface and surface.valid and center and cfg) then return end

  local area = {
    { center.x - 7.9, center.y - 7.9 },
    { center.x + 7.9, center.y + 7.9 }
  }

  -- 1. Swap recipe on assembling machines inside the cell
  if cfg.recipe and prototypes.recipe[cfg.recipe] then
    local machines = surface.find_entities_filtered({
      force = force_name,
      type  = "assembling-machine",
      area  = area
    })
    for _, ent in pairs(machines) do
      if ent.valid then
        local cur = ent.get_recipe()
        if not cur or cur.name ~= cfg.recipe then
          pcall(function() ent.set_recipe(cfg.recipe) end)
        end
      end
    end
  end

  -- 2. Retarget requester chest slots inside the cell
  if cfg.request_slots and #cfg.request_slots > 0 then
    local chests = surface.find_entities_filtered({
      force = force_name,
      name  = "requester-chest",
      area  = area
    })
    for _, chest in pairs(chests) do
      if chest.valid then
        chest.request_from_buffers = true
        local point = chest.get_logistic_point(defines.logistic_member_index.logistic_container)
        if point and point.valid then
          while point.sections_count > 0 do
            point.remove_section(1)
          end
          local sec = point.add_section()
          if sec and sec.valid then
            local idx = 1
            for _, req in ipairs(cfg.request_slots) do
              if req.item and req.count and req.count > 0 and prototypes.item[req.item] then
                sec.set_slot(idx, {
                  value = { type = "item", name = req.item, quality = "normal" },
                  min   = req.count
                })
                idx = idx + 1
              end
            end
          end
        end
      end
    end
  end

  -- 3. Update any circuit/logistic 64-item shutoff signal on machines or inserters
  if cfg.replace_signal_from and cfg.replace_signal_to
     and cfg.replace_signal_from ~= cfg.replace_signal_to then
    local wired = surface.find_entities_filtered({
      force = force_name,
      type  = { "assembling-machine", "inserter" },
      area  = area
    })
    for _, ent in pairs(wired) do
      if ent.valid then
        local cb = ent.get_control_behavior()
        if cb and cb.valid then
          swap_condition_signal(cb, "circuit_condition",  cfg.replace_signal_from, cfg.replace_signal_to)
          swap_condition_signal(cb, "logistic_condition", cfg.replace_signal_from, cfg.replace_signal_to)
        end
      end
    end
  end
end

return B2