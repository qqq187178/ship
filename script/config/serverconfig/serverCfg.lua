serverCfg = {}

-- 本地开发测试的服务器列表
if G_curPlatName() == "0" then 
    serverCfg.allserver = {
        cn = {
            
            -- 线上服务器联调
            -- {name = "CN-93", userip = "bigship-3k-in.raygame1.com", ip = "bigship-3k-web12.raygame1.com,bigship-3k-web12.raygame1.com", port = "15004", isnew = 1, zoneid = 93, oldzoneid = 119, domain = "/gucenter/"},
            -- {name = "CN-999", userip = "bigship001.lunplay.com", ip = "bigship001.lunplay.com,bigship001.lunplay.com", port = "10001", isnew = 1, zoneid = 999, oldzoneid = 0, domain = "/gucenter_test/"},
            
            -- {name = "CN-999", userip = "bigship-3k-in.raygame1.com", ip = "111.230.151.88,111.230.151.88", port = "15001", isnew = 1, zoneid = 993, domain = "/gucenter/"},
            
            -- {name = "CN-1000", userip = "bigship-ger-in.raygame1.com", ip = "bigship-ger-in.raygame1.com,bigship-ger-in.raygame1.com", port = "10000", isnew = 1, oldzoneid = 1000, zoneid = 1000, domain = "/gucenter_test/"},
            -- {name = "yyb-001", userip = "bigship-yyb-web01.raygame1.com", ip = "bigship-yyb-web01.raygame1.com,bigship-yyb-web01.raygame1.com", port = "15001", zoneid = 1, domain = "/gucenter/"},
            
            -- {name = "alabo", userip = "bigship-ar-web01.raygame1.com", ip = "111.230.151.88,111.230.151.88", port = "15007", zoneid = 993, domain = "/gucenter/"},
            
            -- {name = "ger.....", userip = "bigship-ger-in.raygame1.com", ip = "bigship-ger-in.raygame1.com,bigship-ger-in.raygame1.com", port = "10000", zoneid = 1000, domain = "/gucenter_test/"},
            -- {name = "de-196", userip = "bigship-ger-in.raygame1.com", ip = "bigship-ger-web13.raygame1.com,bigship-ger-web13.raygame1.com", port = "15005", zoneid = 196, oldzoneid = 202, domain = "/gucenter/"},
            -- {name = "ger.....", userip = "bigship-ger-in.raygame1.com", ip = "bigship-ger-web01.raygame1.com,bigship-ger-web01.raygame1.com", port = "15001", zoneid = 1, domain = "/gucenter/"},
            -- {name = "de-125", userip = "bigship-ger-in.raygame1.com", ip = "bigship-ger-web07.raygame1.com,bigship-ger-web07.raygame1.com", port = "15017", zoneid = 125, oldzoneid = 131, domain = "/gucenter/"},
            -- {name = "de-267", userip = "bigship-ger-in.raygame1.com", ip = "bigship-ger-web12.raygame1.com,bigship-ger-web12.raygame1.com", port = "15002", oldzoneid = 268, zoneid = 267, domain = "/gucenter/"},
            -- {name = "de-221", userip = "bigship-ger-in.raygame1.com", ip = "bigship-ger-web11.raygame1.com,bigship-ger-web11.raygame1.com", port = "15009", oldzoneid = 228, zoneid = 221, domain = "/gucenter/"},
            -- {name = "de-993", userip = "bigship-ger-in.raygame1.com", ip = "111.230.151.88,111.230.151.88", port = "15019", zoneid = 993, domain = "/gucenter_test/"},
            -- {name = "de-42", userip = "bigship-ger-in.raygame1.com", ip = "bigship-ger-web05.raygame1.com,bigship-ger-web05.raygame1.com", port = "15004", zoneid = 42, oldzoneid = 45, domain = "/gucenter/"},
            -- {name = "de-001", userip = "bigship-ger-in.raygame1.com", ip = "bigship-ger-web01.raygame1.com,bigship-ger-web01.raygame1.com", port = "15001", zoneid = 1, domain = "/gucenter/"},
            -- {name = "de-291", userip = "bigship-ger-in.raygame1.com", ip = "bigship-ger-web03.raygame1.com,bigship-ger-web03.raygame1.com", port = "15001", zoneid = 291, domain = "/gucenter/"},
            -- {name = "de-133", userip = "bigship-ger-in.raygame1.com", ip = "bigship-ger-web08.raygame1.com,bigship-ger-web08.raygame1.com", port = "15013", zoneid = 133, oldzoneid = 154, domain = "/gucenter/"},
            -- {name = "de-100", userip = "bigship-ger-in.raygame1.com", ip = "bigship-ger-web03.raygame1.com,bigship-ger-web03.raygame1.com", port = "15010", zoneid = 100, oldzoneid = 110, domain = "/gucenter/"},
            -- {name = "de-176", userip = "bigship-ger-in.raygame1.com", ip = "bigship-ger-web09.raygame1.com,bigship-ger-web09.raygame1.com", port = "15015", zoneid = 176, oldzoneid = 183, domain = "/gucenter/"},
            -- {name = "de-993", userip = "bigship-ger-in.raygame1.com", ip = "111.230.151.88,111.230.151.88", port = "15019", zoneid = 993, domain = "/gucenter/"},

            -- {name = "tw-001", userip = "bigship001.lunplay.com", ip = "bigship001.lunplay.com,bigship001.lunplay.com", port = "15001", isnew = 1, zoneid = 1, oldzoneid = 7, domain = "/gucenter/"},
            -- {name = "ru.....", userip = "cjzjrulogin.aseugame.com", ip = "111.230.151.88,111.230.151.88", port = "15021", zoneid = 993, domain = "/gucenter/"},
            -- {name = "tw....993.", userip = "bigship001.lunplay.com", ip = "111.230.151.88,111.230.151.88", port = "15009", zoneid = 993, domain = "/gucenter_test/"},
            
            -- {name = "3k-170", userip = "bigship-3k-in.raygame1.com", ip = "bigship-3k-web21.raygame1.com,bigship-3k-web21.raygame1.com", port = "15003", oldzoneid = 170, zoneid = 163, domain = "/gucenter/"},
            -- {name = "3k-1", userip = "bigship-3k-in.raygame1.com", ip = "bigship-3k-web1.raygame1.com,bigship-3k-web1.raygame1.com", port = "15006", oldzoneid = 3, zoneid = 1, domain = "/gucenter/"},
            -- {name = "3k-257", userip = "bigship-3k-in.raygame1.com", ip = "bigship-3k-web38.raygame1.com,bigship-3k-web38.raygame1.com", port = "15003", oldzoneid = 277, zoneid = 257, domain = "/gucenter/"},
            -- {name = "3k-278", userip = "bigship-3k-in.raygame1.com", ip = "bigship-3k-web43.raygame1.com,bigship-3k-web43.raygame1.com", port = "15003", oldzoneid = 282, zoneid = 278, domain = "/gucenter/"},
            -- {name = "3kIOS-993", userip = "bigship-3kios-in.raygame1.com", ip = "111.230.151.88,111.230.151.88", port = "15003", zoneid = 993, domain = "/gucenter/"},
            -- {name = "3kIOS-999", userip = "bigship-3kios-in.raygame1.com", ip = "bigship-3kios-in.raygame1.com,bigship-3kios-in.raygame1.com", port = "10001", zoneid = 999, domain = "/gucenter_test/"},
            -- {name = "3kIOS-51", userip = "bigship-3kios-in.raygame1.com", ip = "bigship-3kios-web13.raygame1.com,bigship-3kios-web13.raygame1.com", port = "15001", oldzoneid = 69, zoneid = 51, domain = "/gucenter/"},
            -- {name = "3k-244", userip = "bigship-3k-in.raygame1.com", ip = "bigship-3k-web21.raygame1.com,bigship-3k-web21.raygame1.com", port = "15003", oldzoneid = 253, zoneid = 244, domain = "/gucenter/"},
            -- {name = "3k-087", userip = "bigship-3k-in.raygame1.com", ip = "bigship-3k-web12.raygame1.com,bigship-3k-web12.raygame1.com", port = "15002", oldzoneid = 114, zoneid = 87, domain = "/gucenter/"},
            -- {name = "3k-001", userip = "bigship-3k-in.raygame1.com", ip = "bigship-3k-web1.raygame1.com,bigship-3k-web1.raygame1.com", port = "15001", oldzoneid = 2, zoneid = 1, domain = "/gucenter/"},
            -- {name = "3k-601", userip = "bigship-3k-in.raygame1.com", ip = "bigship-3k-web5.raygame1.com,bigship-3k-web5.raygame1.com", port = "15005", zoneid = 601, domain = "/gucenter/"},
            
            -- {name = "3kIOS-41", userip = "bigship-3kios-in.raygame1.com", ip = "bigship-3kios-web09.raygame1.com,bigship-3kios-web09.raygame1.com", port = "15002", oldzoneid = 46, zoneid = 41, domain = "/gucenter/"},
            -- {name = "andorid", userip = "bigship-android-in.raygame1.com", ip = "bigship-android-in.raygame1.com,bigship-android-in.raygame1.com", port = "15001", zoneid = 1, domain = "/gucenter/"},
            -- {name = "3kIOS-1", userip = "bigship-3kios-in.raygame1.com", ip = "bigship-3kios-in.raygame1.com,bigship-3kios-in.raygame1.com", port = "15001", zoneid = 1, domain = "/gucenter/"},
            -- {name = "3kIOS-1000", userip = "bigship-3kios-in.raygame1.com", ip = "bigship-3kios-in.raygame1.com,bigship-3kios-in.raygame1.com", port = "10000", zoneid = 1000, domain = "/gucenter_test/"},
            -- {name = "3kIOS-51", userip = "bigship-3kios-in.raygame1.com", ip = "bigship-3kios-web13.raygame1.com,bigship-3kios-web13.raygame1.com", port = "15001", oldzoneid = 55, zoneid = 51, domain = "/gucenter/"},
            -- {name = "3kIOS-090", userip = "bigship-3kios-in.raygame1.com", ip = "bigship-3kios-web13.raygame1.com,bigship-3kios-web13.raygame1.com", port = "15006", oldzoneid = 97, zoneid = 90, domain = "/gucenter/"},
            
            -- {name = "tw-11", userip = "bigship001.lunplay.com", ip = "bigship002.lunplay.com,bigship002.lunplay.com", port = "15007", isnew = 1, zoneid = 11, oldzoneid = 13, domain = "/gucenter/"},
            -- {name = "android_993.", userip = "bigship-android-in.raygame1.com", ip = "111.230.151.88,111.230.151.88", port = "15005", zoneid = 993, domain = "/gucenter_test/"},
            -- {name = "tw-22", userip = "bigship001.lunplay.com", ip = "bigship004.lunplay.com,bigship004.lunplay.com", port = "15003", zoneid = 22, oldzoneid = 23, domain = "/gucenter/"},
            -- {name = "tw-18", userip = "bigship001.lunplay.com", ip = "a12a.lunplay.com,a12a.lunplay.com", port = "15005", zoneid = 18, domain = "/gucenter/"},
            -- {name = "tw-001", userip = "bigship001.lunplay.com", ip = "bigship001.lunplay.com,bigship001.lunplay.com", port = "15001", isnew = 1, zoneid = 1, oldzoneid = 7, domain = "/gucenter/"},
            
            -- {name = "andorid-74", userip = "bigship-android-in.raygame1.com", ip = "bigship-android-web11.raygame1.com,bigship-android-web11.raygame1.com", port = "15003", oldzoneid = 186, zoneid = 74, domain = "/gucenter/"},
            -- {name = "LY-993", userip = "bigship-android-in.raygame1.com", ip = "111.230.151.88,111.230.151.88", port = "15005", zoneid = 993, domain = "/gucenter/"},
            
            -- {name = "LY-028", userip = "bigship-android-in.raygame1.com", ip = "bigship-android-web05.raygame1.com,bigship-android-web05.raygame1.com", port = "15004", zoneid = 28, oldzoneid = 68, domain = "/gucenter/"},
            -- {name = "LY-150", userip = "bigship-android-in.raygame1.com", ip = "bigship-android-web16.raygame1.com,bigship-android-web16.raygame1.com", port = "15008", zoneid = 150, oldzoneid = 165, domain = "/gucenter/"},
            -- {name = "LY-266", userip = "bigship-android-in.raygame1.com", ip = "bigship-android-web19.raygame1.com,bigship-android-web19.raygame1.com", port = "15011", zoneid = 266, domain = "/gucenter/"},
            -- {name = "LY-405", userip = "bigship-android-in.raygame1.com", ip = "bigship-android-web06.raygame1.com,bigship-android-web06.raygame1.com", port = "15001", zoneid = 405, domain = "/gucenter/"},
            -- {name = "LY-297", userip = "bigship-android-in.raygame1.com", ip = "bigship-android-web24.raygame1.com,bigship-android-web24.raygame1.com", port = "15006", zoneid = 297, oldzoneid = 301, domain = "/gucenter/"},
            -- {name = "LY-220", userip = "bigship-android-in.raygame1.com", ip = "bigship-android-web24.raygame1.com,bigship-android-web24.raygame1.com", port = "15009", zoneid = 220, oldzoneid = 241, domain = "/gucenter/"},
            -- {name = "LY-999", userip = "bigship-android-in.raygame1.com", ip = "bigship-android-in.raygame1.com,bigship-android-in.raygame1.com", port = "10001", zoneid = 999, domain = "/gucenter_test/"},

            -- {name = "3k-440", userip = "bigship-3k-in.raygame1.com", ip = "bigship-3k-web15.raygame1.com,bigship-3k-web15.raygame1.com", port = "15002", zoneid = 440, domain = "/gucenter/"},
            -- {name = "3k-043", userip = "bigship-3k-in.raygame1.com", ip = "bigship-3k-web1.raygame1.com,bigship-3k-web1.raygame1.com", port = "15006", oldzoneid = 79, zoneid = 43, domain = "/gucenter/"},
             --{name = "andorid993", userip = "bigship-android-in.raygame1.com", ip = "111.230.151.88,111.230.151.88", port = "15005", zoneid = 993, domain = "/gucenter/"},
            -- {name = "ja-001", userip = "bigship-jp-in.raygame1.com", ip = "bigship-jp-in.raygame1.com,bigship-jp-in.raygame1.com", port = "15001", zoneid = 1, domain = "/gucenter/"},
            -- {name = "3k-20", userip = "bigship-3k-in.raygame1.com", ip = "bigship-3k-web5.raygame1.com,bigship-3k-web5.raygame1.com", port = "15002", zoneid = 20, oldzoneid = 63, domain = "/gucenter/"},
            -- {name = "3k-999", userip = "bigshxip-3k-in.raygame1.com", ip = "bigship-3k-in.raygame1.com,bigship-3k-in.raygame1.com", port = "10001", zoneid = 999, domain = "/gucenter/"},
            -- {name = "andorid999", userip = "203.195.161.240", ip = "203.195.161.240,203.195.161.240", port = "10001", zoneid = 999, domain = "/gucenter_test/"},
            
            -- 本地
            {name = "202-15001", userip = "192.168.8.202", ip = "192.168.8.202,192.168.8.202", port = "15001", isnew = 1, zoneid = 1, domain = "/gucenter/"},
            {name = "202-15002", userip = "192.168.8.202", ip = "192.168.8.202,192.168.8.202", port = "15002", isnew = 1, zoneid = 2, domain = "/gucenter/"},
            {name = "202-15003", userip = "192.168.8.202", ip = "192.168.8.202,192.168.8.202", port = "15003", isnew = 1, zoneid = 3, domain = "/gucenter/"},
            {name = "202-15004", userip = "192.168.8.202", ip = "192.168.8.202,192.168.8.202", port = "15004", isnew = 1, zoneid = 4, domain = "/gucenter/"},
            {name = "202-15005", userip = "192.168.8.202", ip = "192.168.8.202,192.168.8.202", port = "15005", isnew = 1, zoneid = 5, domain = "/gucenter/"},
            {name = "202-15006", userip = "192.168.8.202", ip = "192.168.8.202,192.168.8.202", port = "15006", isnew = 1, zoneid = 6, domain = "/gucenter/"},
            {name = "202-15007", userip = "192.168.8.202", ip = "192.168.8.202,192.168.8.202", port = "15007", isnew = 1, zoneid = 7, domain = "/gucenter/"},
            {name = "202-15008", userip = "192.168.8.202", ip = "192.168.8.202,192.168.8.202", port = "15008", isnew = 1, zoneid = 8, domain = "/gucenter/"},
            {name = "202-15009", userip = "192.168.8.202", ip = "192.168.8.202,192.168.8.202", port = "15009", isnew = 1, zoneid = 9, domain = "/gucenter/"},
            
            {name = "203-15001", userip = "192.168.8.203", ip = "192.168.8.203,192.168.8.203", port = "10000", isnew = 1, zoneid = 1, domain = "/gucenter/"},
            {name = "203-15002", userip = "192.168.8.203", ip = "192.168.8.203,192.168.8.203", port = "10000", isnew = 1, zoneid = 2, domain = "/gucenter/"},
            {name = "203-15003", userip = "192.168.8.203", ip = "192.168.8.203,192.168.8.203", port = "10000", isnew = 1, zoneid = 3, domain = "/gucenter/"},
            {name = "203-15004", userip = "192.168.8.203", ip = "192.168.8.203,192.168.8.203", port = "10000", isnew = 1, zoneid = 4, domain = "/gucenter/"},
            {name = "203-15005", userip = "192.168.8.203", ip = "192.168.8.203,192.168.8.203", port = "10000", isnew = 1, zoneid = 5, domain = "/gucenter/"},
            {name = "203-15006", userip = "192.168.8.203", ip = "192.168.8.203,192.168.8.203", port = "10000", isnew = 1, zoneid = 6, domain = "/gucenter/"},
            {name = "203-15007", userip = "192.168.8.203", ip = "192.168.8.203,192.168.8.203", port = "10000", isnew = 1, zoneid = 7, domain = "/gucenter/"},
            {name = "203-15008", userip = "192.168.8.203", ip = "192.168.8.203,192.168.8.203", port = "10000", isnew = 1, zoneid = 8, domain = "/gucenter/"},
            {name = "203-15009", userip = "192.168.8.203", ip = "192.168.8.203,192.168.8.203", port = "10000", isnew = 1, zoneid = 9, domain = "/gucenter/"},
            
            {name = "205-15001", userip = "192.168.8.205", ip = "192.168.8.205,192.168.8.205", port = "15001", isnew = 1, zoneid = 1, domain = "/gucenter/"},
            {name = "205-15002", userip = "192.168.8.205", ip = "192.168.8.205,192.168.8.205", port = "15002", isnew = 1, zoneid = 2, domain = "/gucenter/"},
            {name = "205-15003", userip = "192.168.8.205", ip = "192.168.8.205,192.168.8.205", port = "15003", isnew = 1, zoneid = 3, domain = "/gucenter/"},
            {name = "205-15004", userip = "192.168.8.205", ip = "192.168.8.205,192.168.8.205", port = "15004", isnew = 1, zoneid = 4, domain = "/gucenter/"},
            {name = "205-15005", userip = "192.168.8.205", ip = "192.168.8.205,192.168.8.205", port = "15005", isnew = 1, zoneid = 5, domain = "/gucenter/"},
            {name = "205-15006", userip = "192.168.8.205", ip = "192.168.8.205,192.168.8.205", port = "15006", isnew = 1, zoneid = 6, domain = "/gucenter/"},
            {name = "205-15007", userip = "192.168.8.205", ip = "192.168.8.205,192.168.8.205", port = "15007", isnew = 1, zoneid = 7, domain = "/gucenter/"},
            {name = "205-15008", userip = "192.168.8.205", ip = "192.168.8.205,192.168.8.205", port = "15008", isnew = 1, zoneid = 8, domain = "/gucenter/"},
            {name = "205-15009", userip = "192.168.8.205", ip = "192.168.8.205,192.168.8.205", port = "15009", isnew = 1, zoneid = 9, domain = "/gucenter/"},
            
            {name = "209-15001", userip = "192.168.8.209", ip = "192.168.8.209,192.168.8.209", port = "15001", isnew = 1, zoneid = 1, domain = "/gucenter/"},
            {name = "209-15002", userip = "192.168.8.209", ip = "192.168.8.209,192.168.8.209", port = "15002", isnew = 1, zoneid = 2, domain = "/gucenter/"},
            {name = "209-15003", userip = "192.168.8.209", ip = "192.168.8.209,192.168.8.209", port = "15003", isnew = 1, zoneid = 3, domain = "/gucenter/"},
            {name = "209-15004", userip = "192.168.8.209", ip = "192.168.8.209,192.168.8.209", port = "15004", isnew = 1, zoneid = 4, domain = "/gucenter/"},
            {name = "209-15005", userip = "192.168.8.209", ip = "192.168.8.209,192.168.8.209", port = "15005", isnew = 1, zoneid = 5, domain = "/gucenter/"},
            {name = "209-15006", userip = "192.168.8.209", ip = "192.168.8.209,192.168.8.209", port = "15006", isnew = 1, zoneid = 6, domain = "/gucenter/"},
            {name = "209-15007", userip = "192.168.8.209", ip = "192.168.8.209,192.168.8.209", port = "15007", isnew = 1, zoneid = 7, domain = "/gucenter/"},
            {name = "209-15008", userip = "192.168.8.209", ip = "192.168.8.209,192.168.8.209", port = "15008", isnew = 1, zoneid = 8, domain = "/gucenter/"},
            {name = "209-15009", userip = "192.168.8.209", ip = "192.168.8.209,192.168.8.209", port = "15009", isnew = 1, zoneid = 9, domain = "/gucenter/"},

        },
    }
    serverCfg.allChatServer = {
        cn = {
            -- {name = "3k-170", ip = "bigship-3k-in.raygame1.com", port = 3071},
            -- {name = "3k-244", ip = "bigship-3k-in.raygame1.com", port = 3031},
            -- {name = "de-291", ip = "bigship-ger-web03.raygame1.com", port = 3001},
            -- {name="LY-405",ip="bigship-android-web06.raygame1.com",port=3001},
            -- 本地
            {name = "202-15001", ip = "192.168.8.202", port = 3001},
            {name = "202-15002", ip = "192.168.8.202", port = 3021},
            {name = "202-15003", ip = "192.168.8.202", port = 3031},
            {name = "202-15004", ip = "192.168.8.202", port = 3041},
            {name = "202-15005", ip = "192.168.8.202", port = 3051},
            {name = "202-15006", ip = "192.168.8.202", port = 3061},
            {name = "202-15007", ip = "192.168.8.202", port = 3071},
            {name = "202-15008", ip = "192.168.8.202", port = 3081},
            {name = "202-15009", ip = "192.168.8.202", port = 3091},
            
            {name = "203-15001", ip = "192.168.8.203", port = 3001},
            {name = "203-15002", ip = "192.168.8.203", port = 3021},
            {name = "203-15003", ip = "192.168.8.203", port = 3031},
            {name = "203-15004", ip = "192.168.8.203", port = 3041},
            {name = "203-15005", ip = "192.168.8.203", port = 3051},
            {name = "203-15006", ip = "192.168.8.203", port = 3061},
            {name = "203-15007", ip = "192.168.8.203", port = 3071},
            {name = "203-15008", ip = "192.168.8.203", port = 3081},
            {name = "203-15009", ip = "192.168.8.203", port = 3091},
            
            {name = "205-15001", ip = "192.168.8.205", port = 3001},
            {name = "205-15002", ip = "192.168.8.205", port = 3021},
            {name = "205-15003", ip = "192.168.8.205", port = 3031},
            {name = "205-15004", ip = "192.168.8.205", port = 3041},
            {name = "205-15005", ip = "192.168.8.205", port = 3051},
            {name = "205-15006", ip = "192.168.8.205", port = 3061},
            {name = "205-15007", ip = "192.168.8.205", port = 3071},
            {name = "205-15008", ip = "192.168.8.205", port = 3081},
            {name = "205-15009", ip = "192.168.8.205", port = 3091},
            
            {name = "209-15001", ip = "192.168.8.209", port = 3001},
            {name = "209-15002", ip = "192.168.8.209", port = 3021},
            {name = "209-15003", ip = "192.168.8.209", port = 3031},
            {name = "209-15004", ip = "192.168.8.209", port = 3041},
            {name = "209-15005", ip = "192.168.8.209", port = 3051},
            {name = "209-15006", ip = "192.168.8.209", port = 3061},
            {name = "209-15007", ip = "192.168.8.209", port = 3071},
            {name = "209-15008", ip = "192.168.8.209", port = 3081},
            {name = "209-15009", ip = "192.168.8.209", port = 3091},
        },
        
    }
    serverCfg.baseUrl = "http://devtank.raysns.com/tank/"
    serverCfg.serverTokenUrl = "getaccess_token.php"
    serverCfg.serverBindCountUrl = "bin_account.php"
    serverCfg.serverUpdatePwdUrl = "updatepwd.php"
    serverCfg.statisticsUrl = ""
    serverCfg.statisticsDir = "/gamemetrics/public/index.php/"
    serverCfg.clientErrLogUrl = ""
    serverCfg.clientErrLogDir = "/tank_client/index.php"
    serverCfg.payUrl = ""
    serverCfg.payDir = "/tank_pay/index.php/googleplay"
    --feed图片
    serverCfg.feedPicUrl = ""
    serverCfg.feedPicDir = "/TankHeroClient/feedPic/"
    serverCfg.feedGameUrl = ""
    serverCfg.feedGameDir = "/TankHeroClient/tankHtml/tank.html"
    serverCfg.updateurl = "market://details?id=com.rayjoy.android.googleplay.tank"
    serverCfg.officialUrl = "http://www.kotank.com"
    serverCfg.svrCfgUrl = "http://app0ts.efunen.com/tankheroclient/getconfig.php"
    serverCfg.pushMessageUrl = "http://192.168.8.202/"
    serverCfg.facebookurl = "https://www.facebook.com/lunplay.superShip"
    serverCfg.discussurl = "https://www.facebook.com/groups/1494575547506675/"
    serverCfg.bbsurl = "http://forum.gamer.com.tw/B.php?bsn=28651&subbsn=0"
else
    
    if G_curPlatName() == "0" then --facebook 台湾
        
        serverCfg.allserver = {
        tw = {{name = "TW-001", userip = "tank-appstore-tw.raysns.com", ip = "tank-appstore-tw.raysns.com", port = "15001", zoneid = 1, domain = "/gucenter/"}, {name = "TW-002", userip = "tank-appstore-tw.raysns.com", ip = "tank-appstore-tw.raysns.com", port = "15002", isnew = 1, zoneid = 2, domain = "/gucenter/"}}}
        serverCfg.allChatServer = {
        tw = {{name = "TW-001", userip = "tank-appstore-tw.raysns.com", ip = "tank-appstore-tw.raysns.com", port = 3001}, {name = "TW-002", ip = "tank-appstore-tw.raysns.com", port = 3021}}}
        serverCfg.baseUrl = ""
        serverCfg.serverTokenUrl = "getaccess_token.php"
        serverCfg.serverBindCountUrl = "bin_account.php"
        serverCfg.serverUpdatePwdUrl = "updatepwd.php"
        
        serverCfg.statisticsUrl = ""
        serverCfg.statisticsDir = "/gamemetrics/public/index.php/"
        serverCfg.clientErrLogUrl = ""
        serverCfg.clientErrLogDir = "/tank_client/index.php"
        serverCfg.payUrl = ""
        serverCfg.payDir = "/tank_pay/index.php/apple"
        --feed图片
        serverCfg.feedPicUrl = ""
        serverCfg.feedPicDir = "/TankHeroClient/feedPic/"
        serverCfg.feedGameUrl = ""
        serverCfg.feedGameDir = "/TankHeroClient/tankHtml/tank.html"
        serverCfg.svrCfgUrl = "http://bigship-3k-in.raygame1.com/tankheroclient/getconfig.php"
        
    elseif G_curPlatName() == "9001001" or G_curPlatName() == "9001003" or G_curPlatName() == "9001007" then
        serverCfg.allserver = {
            cn = {
                {name = "CN-001", userip = "124.205.174.194", ip = "124.205.174.194", port = "15003", zoneid = 1, domain = "/gucenter/", loginurl = "http://tank-3k-01.raysns.com/tank_rayapi/index.php/android3kwanlogin", payurl = "http://tank-3k-01.raysns.com/tank_rayapi/index.php/android3kwanpay", orderurl = "http://tank-3k-01.raysns.com/tank_rayapi/index.php/android3kwanorder"},
                {name = "CN-002", userip = "124.205.174.194", ip = "124.205.174.194", port = "15003", zoneid = 2, domain = "/gucenter/", loginurl = "http://tank-3k-01.raysns.com/tank_rayapi/index.php/android3kwanlogin", payurl = "http://tank-3k-01.raysns.com/tank_rayapi/index.php/android3kwanpay", orderurl = "http://tank-3k-01.raysns.com/tank_rayapi/index.php/android3kwanorder"},
                
            },
            
        }
        serverCfg.allChatServer = {
            cn = {{name = "CN-001", ip = "24.205.174.194", port = 3001},
            {name = "CN-002", ip = "24.205.174.194", port = 3021}, {name = "CN-003", ip = "24.205.174.194", port = 3031}},
            
        }
        
        serverCfg.baseUrl = "http://bigship-3k-in.raygame1.com/gucenter/"
        serverCfg.serverTokenUrl = "getaccess_token.php"
        serverCfg.serverBindCountUrl = "bin_account.php"
        serverCfg.serverUpdatePwdUrl = "updatepwd.php"
        serverCfg.statisticsUrl = ""
        serverCfg.statisticsDir = "/gamemetrics/public/index.php/"
        serverCfg.clientErrLogUrl = ""
        serverCfg.clientErrLogDir = "/tank_client/index.php"
        serverCfg.payUrl = ""
        serverCfg.payDir = ""
        --feed图片
        serverCfg.feedPicUrl = ""
        serverCfg.feedPicDir = "/tankheroclient/feedPic/"
        serverCfg.feedGameUrl = ""
        serverCfg.feedGameDir = "/tankheroclient/tankHtml/tank.html"
        serverCfg.updateurl = ""
        serverCfg.bbsurl = ""
        serverCfg.customerurl = ""
        serverCfg.svrCfgUrl = "http://bigship-3k-in.raygame1.com/tankheroclient/getconfig.php"
        serverCfg.pushMessageUrl = "http://bigship-3k-in.raygame1.com/"
    elseif G_curPlatName() == "9002001" or G_curPlatName() == "9002002" or G_curPlatName() == "9002004" then
        serverCfg.allserver = {
            cn = {
                {name = "CN-001", userip = "124.205.174.194", ip = "124.205.174.194", port = "15003", zoneid = 1, domain = "/gucenter/", loginurl = "http://tank-3k-01.raysns.com/tank_rayapi/index.php/android3kwanlogin", payurl = "http://tank-3k-01.raysns.com/tank_rayapi/index.php/android3kwanpay", orderurl = "http://tank-3k-01.raysns.com/tank_rayapi/index.php/android3kwanorder"},
                {name = "CN-002", userip = "124.205.174.194", ip = "124.205.174.194", port = "15003", zoneid = 2, domain = "/gucenter/", loginurl = "http://tank-3k-01.raysns.com/tank_rayapi/index.php/android3kwanlogin", payurl = "http://tank-3k-01.raysns.com/tank_rayapi/index.php/android3kwanpay", orderurl = "http://tank-3k-01.raysns.com/tank_rayapi/index.php/android3kwanorder"},
                
            },
            
        }
        serverCfg.allChatServer = {
            cn = {{name = "CN-001", ip = "24.205.174.194", port = 3001},
            {name = "CN-002", ip = "24.205.174.194", port = 3021}, {name = "CN-003", ip = "24.205.174.194", port = 3031}},
            
        }
        
        serverCfg.baseUrl = "http://192.168.8.202/gucenter/"
        serverCfg.serverTokenUrl = "getaccess_token.php"
        serverCfg.serverBindCountUrl = "bin_account.php"
        serverCfg.serverUpdatePwdUrl = "updatepwd.php"
        serverCfg.statisticsUrl = ""
        serverCfg.statisticsDir = "/gamemetrics/public/index.php/"
        serverCfg.clientErrLogUrl = ""
        serverCfg.clientErrLogDir = "/tank_client/index.php"
        serverCfg.payUrl = ""
        serverCfg.payDir = ""
        --feed图片
        serverCfg.feedPicUrl = ""
        serverCfg.feedPicDir = "/tankheroclient/feedPic/"
        serverCfg.feedGameUrl = ""
        serverCfg.feedGameDir = "/tankheroclient/tankHtml/tank.html"
        serverCfg.updateurl = ""
        serverCfg.bbsurl = ""
        serverCfg.customerurl = ""
        serverCfg.svrCfgUrl = "http://bigship-3kios-in.raygame1.com/tankheroclient/getconfig.php"
    elseif G_curPlatName() == "9001002" then
        serverCfg.allserver = {
            cn = {
                {name = "CN-001", userip = "124.205.174.194", ip = "124.205.174.194", port = "15003", zoneid = 1, domain = "/gucenter/", loginurl = "http://tank-3k-01.raysns.com/tank_rayapi/index.php/android3kwanlogin", payurl = "http://tank-3k-01.raysns.com/tank_rayapi/index.php/android3kwanpay", orderurl = "http://tank-3k-01.raysns.com/tank_rayapi/index.php/android3kwanorder"},
                {name = "CN-002", userip = "124.205.174.194", ip = "124.205.174.194", port = "15003", zoneid = 2, domain = "/gucenter/", loginurl = "http://tank-3k-01.raysns.com/tank_rayapi/index.php/android3kwanlogin", payurl = "http://tank-3k-01.raysns.com/tank_rayapi/index.php/android3kwanpay", orderurl = "http://tank-3k-01.raysns.com/tank_rayapi/index.php/android3kwanorder"},
                
            },
            
        }
        serverCfg.allChatServer = {
            cn = {{name = "CN-001", ip = "24.205.174.194", port = 3001},
            {name = "CN-002", ip = "24.205.174.194", port = 3021}, {name = "CN-003", ip = "24.205.174.194", port = 3031}},
            
        }
        
        serverCfg.baseUrl = "http://192.168.8.202/gucenter/"
        serverCfg.serverTokenUrl = "getaccess_token.php"
        serverCfg.serverBindCountUrl = "bin_account.php"
        serverCfg.serverUpdatePwdUrl = "updatepwd.php"
        serverCfg.statisticsUrl = ""
        serverCfg.statisticsDir = "/gamemetrics/public/index.php/"
        serverCfg.clientErrLogUrl = ""
        serverCfg.clientErrLogDir = "/tank_client/index.php"
        serverCfg.payUrl = ""
        serverCfg.payDir = ""
        --feed图片
        serverCfg.feedPicUrl = ""
        serverCfg.feedPicDir = "/tankheroclient/feedPic/"
        serverCfg.feedGameUrl = ""
        serverCfg.feedGameDir = "/tankheroclient/tankHtml/tank.html"
        serverCfg.updateurl = ""
        serverCfg.bbsurl = ""
        serverCfg.customerurl = ""
        serverCfg.svrCfgUrl = "http://bigship-3k-in.raygame1.com/tankheroclient/getconfig.php"
    elseif G_curPlatName() == "9003001" or G_curPlatName() == "9003071" or G_curPlatName() == "9003072" or G_curPlatName() == "9003073" or G_curPlatName() == "9003074"
        or G_curPlatName() == "9003075" or G_curPlatName() == "9003076" or G_curPlatName() == "9003077" or G_curPlatName() == "9003079" or G_curPlatName() == "9003082" or G_curPlatName() == "9003083" or G_curPlatName() == "9003084" or G_curPlatName() == "9003096" then
        serverCfg.allserver = {
            cn = {
                {name = "CN-001", userip = "bigship-android-in.raygame1.com", ip = "bigship-android-in.raygame1.com", port = "15001", zoneid = 1, domain = "/gucenter/", loginurl = "http://bigship-android-in.raygame1.com/tank_rayapi/index.php/android3kwanlogin", payurl = "http://bigship-android-in.raygame1.com/tank_rayapi/index.php/android3kwanpay", orderurl = "http://bigship-android-in.raygame1.com/tank_rayapi/index.php/android3kwanorder"},
                
            },
            
        }
        serverCfg.allChatServer = {
        cn = {{name = "CN-001", ip = "bigship-android-in.raygame1.com", port = 3001}, }}
        
        serverCfg.baseUrl = "http://bigship-android-in.raygame1.com/gucenter/"
        serverCfg.serverTokenUrl = "getaccess_token.php"
        serverCfg.serverBindCountUrl = "bin_account.php"
        serverCfg.serverUpdatePwdUrl = "updatepwd.php"
        serverCfg.statisticsUrl = ""
        serverCfg.statisticsDir = "/gamemetrics/public/index.php/"
        serverCfg.clientErrLogUrl = ""
        serverCfg.clientErrLogDir = "/tank_client/index.php"
        serverCfg.payUrl = ""
        serverCfg.payDir = ""
        --feed图片
        serverCfg.feedPicUrl = ""
        serverCfg.feedPicDir = "/tankheroclient/feedPic/"
        serverCfg.feedGameUrl = ""
        serverCfg.feedGameDir = "/tankheroclient/tankHtml/tank.html"
        serverCfg.updateurl = ""
        serverCfg.bbsurl = ""
        serverCfg.customerurl = ""
        serverCfg.svrCfgUrl = "http://bigship-android-in.raygame1.com/tankheroclient/getconfig.php"
        serverCfg.pushMessageUrl = "http://bigship-android-in.raygame1.com/"
    elseif G_curPlatName() == "9004001" or G_curPlatName() == "9004002" or G_curPlatName() == "9004003" or G_curPlatName() == "9004004" or G_curPlatName() == "9004005" or G_curPlatName() == "9004006" or G_curPlatName() == "9004007" or G_curPlatName() == "9004008" or G_curPlatName() == "9004010" or G_curPlatName() == "9004011" or G_curPlatName() == "9004012" or G_curPlatName() == "9004013" or G_curPlatName() == "9004014" or G_curPlatName() == "9004015" or G_curPlatName() == "9004016" or G_curPlatName() == "9004017" or G_curPlatName() == "9004018" or G_curPlatName() == "9004019" or G_curPlatName() == "9004020" or G_curPlatName() == "9004021" or G_curPlatName() == "9004022" or G_curPlatName() == "9004023" or G_curPlatName() == "9004024" or G_curPlatName() == "9004025" or G_curPlatName() == "9004026" or G_curPlatName() == "9004027" or G_curPlatName() == "9004028" or G_curPlatName() == "9004029" or G_curPlatName() == "9004030" or G_curPlatName() == "9004031" or G_curPlatName() == "9004032" or G_curPlatName() == "9004035" or G_curPlatName() == "9004036" then
        serverCfg.allserver = {
            tw = {
                {name = "TW-001", userip = "bigship001.lunplay.com", ip = "bigship001.lunplay.com", port = "15001", zoneid = 1, domain = "/gucenter/", loginurl = "http://bigship001.lunplay.com/tank_rayapi/index.php/android3kwanlogin", payurl = "http://bigship001.lunplay.com/tank_rayapi/index.php/android3kwanpay", orderurl = "http://bigship001.lunplay.com/tank_rayapi/index.php/android3kwanorder"},
                
            },
            
        }
        serverCfg.allChatServer = {
        tw = {{name = "TW-001", ip = "bigship001.lunplay.com", port = 3001}, }}
        
        serverCfg.baseUrl = "http://bigship001.lunplay.com/gucenter/"
        serverCfg.serverTokenUrl = "getaccess_token.php"
        serverCfg.serverBindCountUrl = "bin_account.php"
        serverCfg.serverUpdatePwdUrl = "updatepwd.php"
        serverCfg.statisticsUrl = ""
        serverCfg.statisticsDir = "/gamemetrics/public/index.php/"
        serverCfg.clientErrLogUrl = ""
        serverCfg.clientErrLogDir = "/tank_client/index.php"
        serverCfg.payUrl = ""
        serverCfg.payDir = ""
        --feed图片
        serverCfg.feedPicUrl = ""
        serverCfg.feedPicDir = "/tankheroclient/feedPic/"
        serverCfg.feedGameUrl = ""
        serverCfg.feedGameDir = "/tankheroclient/tankHtml/tank.html"
        serverCfg.updateurl = ""
        serverCfg.facebookurl = "https://www.facebook.com/lunplay.ship/"
        serverCfg.bbsurl = "http://forum.gamer.com.tw/B.php?bsn=28651&subbsn=0"
        serverCfg.discussurl = "https://www.facebook.com/groups/1494575547506675/"
        serverCfg.customerurl = "http://tb.53kf.com/webCompany.php?arg=9007751&style=1"
        serverCfg.svrCfgUrl = "http://bigship001.lunplay.com/tankheroclient/getconfig.php"
    elseif G_curPlatName() == "9005001" or G_curPlatName() == "9005002" or G_curPlatName() == "9005047" then
        serverCfg.allserver = {
            de = {
                {name = "DE-001", userip = "bigship-ger-in.raygame1.com", ip = "bigship-ger-in.raygame1.com", port = "15001", zoneid = 1, domain = "/gucenter/", loginurl = "http://bigship-ger-in.raygame1.com/tank_rayapi/index.php/android3kwanlogin", payurl = "http://bigship-ger-in.raygame1.com/tank_rayapi/index.php/", orderurl = "http://bigship-ger-in.raygame1.com/tank_rayapi/index.php/"},
                
            },
            
        }
        serverCfg.allChatServer = {
        de = {{name = "DE-001", ip = "bigship-ger-web01.raygame1.com", port = 3001}, }}
        
        serverCfg.baseUrl = "http://bigship-ger-in.raygame1.com/gucenter/"
        serverCfg.serverTokenUrl = "getaccess_token.php"
        serverCfg.serverBindCountUrl = "bin_account.php"
        serverCfg.serverUpdatePwdUrl = "updatepwd.php"
        serverCfg.statisticsUrl = ""
        serverCfg.statisticsDir = "/gamemetrics/public/index.php/"
        serverCfg.clientErrLogUrl = ""
        serverCfg.clientErrLogDir = "/tank_client/index.php"
        serverCfg.payUrl = ""
        serverCfg.payDir = ""
        --feed图片
        serverCfg.feedPicUrl = ""
        serverCfg.feedPicDir = "/tankheroclient/feedPic/"
        serverCfg.feedGameUrl = ""
        serverCfg.feedGameDir = "/tankheroclient/tankHtml/tank.html"
        serverCfg.updateurl = ""
        serverCfg.facebookurl = "https://www.facebook.com/Flotten-Kommando-Community-681743588593889"
        serverCfg.bbsurl = ""
        serverCfg.discussurl = ""
        serverCfg.customerurl = ""
        serverCfg.svrCfgUrl = "http://bigship-ger-in.raygame1.com/tankheroclient/getconfig.php"
        serverCfg.pushMessageUrl = "http://bigship-ger-in.raygame1.com/"
    elseif G_curPlatName() == "9006001" or G_curPlatName() == "9006002" then
        serverCfg.allserver = {
            fr = {
                {name = "FR-001", userip = "bigship-fr-in.raygame1.com", ip = "bigship-fr-in.raygame1.com", port = "15001", zoneid = 1, domain = "/gucenter/", loginurl = "http://bigship-fr-in.raygame1.com/tank_rayapi/index.php/android3kwanlogin", payurl = "http://bigship-fr-in.raygame1.com/tank_rayapi/index.php/", orderurl = "http://bigship-fr-in.raygame1.com/tank_rayapi/index.php/"},
                
            },
            
        }
        serverCfg.allChatServer = {
        fr = {{name = "FR-001", ip = "bigship-fr-in.raygame1.com", port = 3001}, }}
        
        serverCfg.baseUrl = "http://bigship-fr-in.raygame1.com/gucenter/"
        serverCfg.serverTokenUrl = "getaccess_token.php"
        serverCfg.serverBindCountUrl = "bin_account.php"
        serverCfg.serverUpdatePwdUrl = "updatepwd.php"
        serverCfg.statisticsUrl = ""
        serverCfg.statisticsDir = "/gamemetrics/public/index.php/"
        serverCfg.clientErrLogUrl = ""
        serverCfg.clientErrLogDir = "/tank_client/index.php"
        serverCfg.payUrl = ""
        serverCfg.payDir = ""
        --feed图片
        serverCfg.feedPicUrl = ""
        serverCfg.feedPicDir = "/tankheroclient/feedPic/"
        serverCfg.feedGameUrl = ""
        serverCfg.feedGameDir = "/tankheroclient/tankHtml/tank.html"
        serverCfg.updateurl = ""
        serverCfg.facebookurl = "https://www.facebook.com/battleshipcommander"
        serverCfg.bbsurl = ""
        serverCfg.discussurl = ""
        serverCfg.customerurl = ""
        serverCfg.svrCfgUrl = "http://bigship-fr-in.raygame1.com/tankheroclient/getconfig.php"
        
    elseif G_curPlatName() == "9007001" or G_curPlatName() == "9007002" or G_curPlatName() == "9007006" or G_curPlatName() == "9007008" or G_curPlatName() == "9007010" or G_curPlatName() == "9007012" or G_curPlatName() == "9007013" or G_curPlatName() == "9007015" or G_curPlatName() == "9007017" or G_curPlatName() == "9007019" or G_curPlatName() == "9007021" or G_curPlatName() == "9007023" then
        serverCfg.allserver = {
            ja = {
                {name = "JA-001", userip = "bigship-jp-in.raygame1.com", ip = "bigship-jp-in.raygame1.com", port = "15001", zoneid = 1, domain = "/gucenter/", loginurl = "http://bigship-jp-in.raygame1.com/tank_rayapi/index.php/android3kwanlogin", payurl = "http://bigship-jp-in.raygame1.com/tank_rayapi/index.php/", orderurl = "http://bigship-jp-in.raygame1.com/tank_rayapi/index.php/"},
                
            },
            
        }
        serverCfg.allChatServer = {
        ja = {{name = "JA-001", ip = "bigship-jp-in.raygame1.com", port = 3001}, }}
        
        serverCfg.baseUrl = "http://bigship-jp-in.raygame1.com/gucenter/"
        serverCfg.serverTokenUrl = "getaccess_token.php"
        serverCfg.serverBindCountUrl = "bin_account.php"
        serverCfg.serverUpdatePwdUrl = "updatepwd.php"
        serverCfg.statisticsUrl = ""
        serverCfg.statisticsDir = "/gamemetrics/public/index.php/"
        serverCfg.clientErrLogUrl = ""
        serverCfg.clientErrLogDir = "/tank_client/index.php"
        serverCfg.payUrl = ""
        serverCfg.payDir = ""
        --feed图片
        serverCfg.feedPicUrl = ""
        serverCfg.feedPicDir = "/tankheroclient/feedPic/"
        serverCfg.feedGameUrl = ""
        serverCfg.feedGameDir = "/tankheroclient/tankHtml/tank.html"
        serverCfg.updateurl = ""
        serverCfg.facebookurl = "https://www.facebook.com/Flotten-Kommando-Community-681743588593889"
        serverCfg.bbsurl = ""
        serverCfg.discussurl = ""
        serverCfg.customerurl = ""
        serverCfg.svrCfgUrl = "http://bigship-jp-in.raygame1.com/tankheroclient/getconfig.php"
        
    elseif G_curPlatName() == "9008001" or G_curPlatName() == "9008002" then
        serverCfg.allserver = {
            cn = {
                {name = "CN-001", userip = "cjjds1.efunfun.com", ip = "cjjds1.efunfun.com", port = "15001", zoneid = 1, domain = "/gucenter/", loginurl = "http://cjjds1.efunfun.com/tank_rayapi/index.php/android3kwanlogin", payurl = "http://cjjds1.efunfun.com/tank_rayapi/index.php/android3kwanpay", orderurl = "http://cjjds1.efunfun.com/tank_rayapi/index.php/android3kwanorder"},
                
            },
            
        }
        serverCfg.allChatServer = {
        cn = {{name = "CN-001", ip = "cjjds1.efunfun.com", port = 3001}, }}
        
        serverCfg.baseUrl = "http://cjjds1.efunfun.com/gucenter/"
        serverCfg.serverTokenUrl = "getaccess_token.php"
        serverCfg.serverBindCountUrl = "bin_account.php"
        serverCfg.serverUpdatePwdUrl = "updatepwd.php"
        serverCfg.statisticsUrl = ""
        serverCfg.statisticsDir = "/gamemetrics/public/index.php/"
        serverCfg.clientErrLogUrl = ""
        serverCfg.clientErrLogDir = "/tank_client/index.php"
        serverCfg.payUrl = ""
        serverCfg.payDir = ""
        --feed图片
        serverCfg.feedPicUrl = ""
        serverCfg.feedPicDir = "/tankheroclient/feedPic/"
        serverCfg.feedGameUrl = ""
        serverCfg.feedGameDir = "/tankheroclient/tankHtml/tank.html"
        serverCfg.updateurl = ""
        serverCfg.bbsurl = ""
        serverCfg.customerurl = ""
        serverCfg.svrCfgUrl = "http://cjjds1.efunfun.com/tankheroclient/getconfig.php"
        serverCfg.pushMessageUrl = "http://cjjds1.efunfun.com/"
        
    elseif G_curPlatName() == "9009001" or G_curPlatName() == "9009002" or G_curPlatName() == "9009005" then
        serverCfg.allserver = {
            ru = {
                {name = "RU-001", userip = "cjzjrulogin.aseugame.com", ip = "cjzjrulogin.aseugame.com", port = "15001", zoneid = 1, domain = "/gucenter/", loginurl = "http://cjzjrulogin.aseugame.com/tank_rayapi/index.php/android3kwanlogin", payurl = "http://cjzjrulogin.aseugame.com/tank_rayapi/index.php/", orderurl = "http://cjzjrulogin.aseugame.com/tank_rayapi/index.php/"},
                
            },
            
        }
        serverCfg.allChatServer = {
        ru = {{name = "RU-001", ip = "cjzjrulogin.aseugame.com", port = 3001}, }}
        
        serverCfg.baseUrl = "http://cjzjrulogin.aseugame.com/gucenter/"
        serverCfg.serverTokenUrl = "getaccess_token.php"
        serverCfg.serverBindCountUrl = "bin_account.php"
        serverCfg.serverUpdatePwdUrl = "updatepwd.php"
        serverCfg.statisticsUrl = ""
        serverCfg.statisticsDir = "/gamemetrics/public/index.php/"
        serverCfg.clientErrLogUrl = ""
        serverCfg.clientErrLogDir = "/tank_client/index.php"
        serverCfg.payUrl = ""
        serverCfg.payDir = ""
        --feed图片
        serverCfg.feedPicUrl = ""
        serverCfg.feedPicDir = "/tankheroclient/feedPic/"
        serverCfg.feedGameUrl = ""
        serverCfg.feedGameDir = "/tankheroclient/tankHtml/tank.html"
        serverCfg.updateurl = ""
        serverCfg.facebookurl = "https://vk.com/oceanblitz2016"
        serverCfg.bbsurl = ""
        serverCfg.discussurl = ""
        serverCfg.customerurl = ""
        serverCfg.svrCfgUrl = "http://cjzjrulogin.aseugame.com/tankheroclient/getconfig.php"
        
    elseif G_curPlatName() == "9010001" then
        serverCfg.allserver = {
            cn = {
                {name = "CN-001", userip = "bigship-yyb-web01.raygame1.com", ip = "bigship-yyb-web01.raygame1.com", port = "15001", zoneid = 1, domain = "/gucenter/", loginurl = "http://bigship-yyb-web01.raygame1.com/tank_rayapi/index.php/android3kwanlogin", payurl = "http://bigship-yyb-web01.raygame1.com/tank_rayapi/index.php/android3kwanpay", orderurl = "http://bigship-yyb-web01.raygame1.com/tank_rayapi/index.php/android3kwanorder"},
                
            },
            
        }
        serverCfg.allChatServer = {
        cn = {{name = "CN-001", ip = "bigship-yyb-web01.raygame1.com", port = 3001}, }}
        
        serverCfg.baseUrl = "http://bigship-yyb-web01.raygame1.com/gucenter/"
        serverCfg.serverTokenUrl = "getaccess_token.php"
        serverCfg.serverBindCountUrl = "bin_account.php"
        serverCfg.serverUpdatePwdUrl = "updatepwd.php"
        serverCfg.statisticsUrl = ""
        serverCfg.statisticsDir = "/gamemetrics/public/index.php/"
        serverCfg.clientErrLogUrl = ""
        serverCfg.clientErrLogDir = "/tank_client/index.php"
        serverCfg.payUrl = ""
        serverCfg.payDir = ""
        --feed图片
        serverCfg.feedPicUrl = ""
        serverCfg.feedPicDir = "/tankheroclient/feedPic/"
        serverCfg.feedGameUrl = ""
        serverCfg.feedGameDir = "/tankheroclient/tankHtml/tank.html"
        serverCfg.updateurl = ""
        serverCfg.bbsurl = ""
        serverCfg.customerurl = ""
        serverCfg.svrCfgUrl = "http://bigship-yyb-web01.raygame1.com/tankheroclient/getconfig.php"
        serverCfg.pushMessageUrl = "http://bigship-yyb-web01.raygame1.com/"
    elseif G_curPlatName() == "9011001" or G_curPlatName() == "9011002" or G_curPlatName() == "9011003" or G_curPlatName() == "9011004" or G_curPlatName() == "9011005" or G_curPlatName() == "9011006" then
        serverCfg.allserver = {
            ko = {
                {name = "KO-001", userip = "bigship-kr-in.happyuniverse.com", ip = "bigship-kr-in.happyuniverse.com", port = "15001", zoneid = 1, domain = "/gucenter/", loginurl = "http://bigship-kr-in.happyuniverse.com/tank_rayapi/index.php/android3kwanlogin", payurl = "http://bigship-kr-in.happyuniverse.com/tank_rayapi/index.php/", orderurl = "http://bigship-kr-in.happyuniverse.com/tank_rayapi/index.php/"},
                
            },
            
        }
        serverCfg.allChatServer = {
        ko = {{name = "KO-001", ip = "bigship-kr-in.happyuniverse.com", port = 3001}, }}
        
        serverCfg.baseUrl = "http://bigship-kr-in.happyuniverse.com/gucenter/"
        serverCfg.serverTokenUrl = "getaccess_token.php"
        serverCfg.serverBindCountUrl = "bin_account.php"
        serverCfg.serverUpdatePwdUrl = "updatepwd.php"
        serverCfg.statisticsUrl = ""
        serverCfg.statisticsDir = "/gamemetrics/public/index.php/"
        serverCfg.clientErrLogUrl = ""
        serverCfg.clientErrLogDir = "/tank_client/index.php"
        serverCfg.payUrl = ""
        serverCfg.payDir = ""
        --feed图片
        serverCfg.feedPicUrl = ""
        serverCfg.feedPicDir = "/tankheroclient/feedPic/"
        serverCfg.feedGameUrl = ""
        serverCfg.feedGameDir = "/tankheroclient/tankHtml/tank.html"
        serverCfg.updateurl = ""
        serverCfg.facebookurl = "https://www.facebook.com/huships"
        serverCfg.bbsurl = ""
        serverCfg.discussurl = ""
        serverCfg.customerurl = ""
        serverCfg.svrCfgUrl = "http://bigship-kr-in.happyuniverse.com/tankheroclient/getconfig.php"
        
    elseif G_curPlatName() == "9012001" or G_curPlatName() == "9012002" or G_curPlatName() == "9012004" or G_curPlatName() == "9012006" or G_curPlatName() == "9012007" or G_curPlatName() == "9012008" or G_curPlatName() == "9012009" then
        serverCfg.allserver = {
            en = {
                {name = "EN-001", userip = "bigship-na-in.raygame1.com", ip = "bigship-na-in.raygame1.com", port = "15001", zoneid = 1, domain = "/gucenter/", loginurl = "http://bigship-na-in.raygame1.com/tank_rayapi/index.php/android3kwanlogin", payurl = "http://bigship-na-in.raygame1.com/tank_rayapi/index.php/", orderurl = "http://bigship-na-in.raygame1.com/tank_rayapi/index.php/"},
                
            },
            
        }
        serverCfg.allChatServer = {
        en = {{name = "EN-001", ip = "bigship-na-in.raygame1.com", port = 3001}, }}
        
        serverCfg.baseUrl = "http://bigship-na-in.raygame1.com/gucenter/"
        serverCfg.serverTokenUrl = "getaccess_token.php"
        serverCfg.serverBindCountUrl = "bin_account.php"
        serverCfg.serverUpdatePwdUrl = "updatepwd.php"
        serverCfg.statisticsUrl = ""
        serverCfg.statisticsDir = "/gamemetrics/public/index.php/"
        serverCfg.clientErrLogUrl = ""
        serverCfg.clientErrLogDir = "/tank_client/index.php"
        serverCfg.payUrl = ""
        serverCfg.payDir = ""
        --feed图片
        serverCfg.feedPicUrl = ""
        serverCfg.feedPicDir = "/tankheroclient/feedPic/"
        serverCfg.feedGameUrl = ""
        serverCfg.feedGameDir = "/tankheroclient/tankHtml/tank.html"
        serverCfg.updateurl = ""
        serverCfg.facebookurl = "https://www.facebook.com/Super-Fleets-Community-1036048203083992/?ref=settings"
        serverCfg.bbsurl = ""
        serverCfg.discussurl = ""
        serverCfg.customerurl = ""
        serverCfg.svrCfgUrl = "http://bigship-na-in.raygame1.com/tankheroclient/getconfig.php"
    elseif G_curPlatName() == "9013001" or G_curPlatName() == "9013002" then
        serverCfg.allserver = {
            ar = {
                {name = "AR-001", userip = "bigship-ar-web01.raygame1.com", ip = "bigship-ar-web01.raygame1.com", port = "15001", zoneid = 1, domain = "/gucenter/", loginurl = "http://bigship-ar-web01.raygame1.com/tank_rayapi/index.php/android3kwanlogin", payurl = "http://bigship-ar-web01.raygame1.com/tank_rayapi/index.php/", orderurl = "http://bigship-ar-web01.raygame1.com/tank_rayapi/index.php/"},
                
            },
            
        }
        serverCfg.allChatServer = {
        ar = {{name = "AR-001", ip = "bigship-ar-web01.raygame1.com", port = 3001}, }}
        
        serverCfg.baseUrl = "http://bigship-ar-web01.raygame1.com/gucenter/"
        serverCfg.serverTokenUrl = "getaccess_token.php"
        serverCfg.serverBindCountUrl = "bin_account.php"
        serverCfg.serverUpdatePwdUrl = "updatepwd.php"
        serverCfg.statisticsUrl = ""
        serverCfg.statisticsDir = "/gamemetrics/public/index.php/"
        serverCfg.clientErrLogUrl = ""
        serverCfg.clientErrLogDir = "/tank_client/index.php"
        serverCfg.payUrl = ""
        serverCfg.payDir = ""
        --feed图片
        serverCfg.feedPicUrl = ""
        serverCfg.feedPicDir = "/tankheroclient/feedPic/"
        serverCfg.feedGameUrl = ""
        serverCfg.feedGameDir = "/tankheroclient/tankHtml/tank.html"
        serverCfg.updateurl = ""
        serverCfg.facebookurl = "https://www.facebook.com/Super-Fleets-Community-1036048203083992/?ref=settings"
        serverCfg.bbsurl = ""
        serverCfg.discussurl = ""
        serverCfg.customerurl = ""
        serverCfg.svrCfgUrl = "http://bigship-ar-web01.raygame1.com/tankheroclient/getconfig.php"
        serverCfg.pushMessageUrl = "http://bigship-ar-web01.raygame1.com/"
    elseif G_curPlatName() == "9014001" or G_curPlatName() == "9014002" or G_curPlatName() == "9014005" then
        serverCfg.allserver = {
            en = {
                {name = "IN-001", userip = "cjzjyn01.efunen.com", ip = "cjzjyn01.efunen.com", port = "15001", zoneid = 1, domain = "/gucenter/", loginurl = "http://cjzjyn01.efunen.com/tank_rayapi/index.php/android3kwanlogin", payurl = "http://cjzjyn01.efunen.com/tank_rayapi/index.php/", orderurl = "http://cjzjyn01.efunen.com/tank_rayapi/index.php/"},
                
            },
            
        }
        serverCfg.allChatServer = {
        en = {{name = "IN-001", ip = "cjzjyn01.efunen.com", port = 3001}, }}
        
        serverCfg.baseUrl = "http://cjzjyn01.efunen.com/gucenter/"
        serverCfg.serverTokenUrl = "getaccess_token.php"
        serverCfg.serverBindCountUrl = "bin_account.php"
        serverCfg.serverUpdatePwdUrl = "updatepwd.php"
        serverCfg.statisticsUrl = ""
        serverCfg.statisticsDir = "/gamemetrics/public/index.php/"
        serverCfg.clientErrLogUrl = ""
        serverCfg.clientErrLogDir = "/tank_client/index.php"
        serverCfg.payUrl = ""
        serverCfg.payDir = ""
        --feed图片
        serverCfg.feedPicUrl = ""
        serverCfg.feedPicDir = "/tankheroclient/feedPic/"
        serverCfg.feedGameUrl = ""
        serverCfg.feedGameDir = "/tankheroclient/tankHtml/tank.html"
        serverCfg.updateurl = ""
        serverCfg.facebookurl = "https://www.facebook.com/1698057447119486"
        serverCfg.bbsurl = ""
        serverCfg.discussurl = ""
        serverCfg.customerurl = ""
        serverCfg.svrCfgUrl = "http://cjzjyn01.efunen.com/tankheroclient/getconfig.php"
        serverCfg.pushMessageUrl = "http://jzjyn01.efunen.com/"
    elseif G_curPlatName() == "9015001" or G_curPlatName() == "9015002" or G_curPlatName() == "9015004" then
        serverCfg.allserver = {
            en = {
                {name = "EN-001", userip = "bigship-sing-web01.gamedreamer.com.tw", ip = "bigship-sing-web01.gamedreamer.com.tw", port = "15001", zoneid = 1, domain = "/gucenter/", loginurl = "http://bigship-sing-web01.gamedreamer.com.tw/tank_rayapi/index.php/android3kwanlogin", payurl = "http://bigship-sing-web01.gamedreamer.com.tw/tank_rayapi/index.php/android3kwanpay", orderurl = "http://bigship-sing-web01.gamedreamer.com.tw/tank_rayapi/index.php/android3kwanorder"},
                
            },
            
        }
        serverCfg.allChatServer = {
        en = {{name = "EN-001", ip = "bigship-sing-web01.gamedreamer.com.tw", port = 3001}, }}
        
        serverCfg.baseUrl = "http://bigship-sing-web01.gamedreamer.com.tw/gucenter/"
        serverCfg.serverTokenUrl = "getaccess_token.php"
        serverCfg.serverBindCountUrl = "bin_account.php"
        serverCfg.serverUpdatePwdUrl = "updatepwd.php"
        serverCfg.statisticsUrl = ""
        serverCfg.statisticsDir = "/gamemetrics/public/index.php/"
        serverCfg.clientErrLogUrl = ""
        serverCfg.clientErrLogDir = "/tank_client/index.php"
        serverCfg.payUrl = ""
        serverCfg.payDir = ""
        --feed图片
        serverCfg.feedPicUrl = ""
        serverCfg.feedPicDir = "/tankheroclient/feedPic/"
        serverCfg.feedGameUrl = ""
        serverCfg.feedGameDir = "/tankheroclient/tankHtml/tank.html"
        serverCfg.updateurl = ""
        serverCfg.bbsurl = ""
        serverCfg.customerurl = ""
        serverCfg.svrCfgUrl = "http://bigship-sing-web01.gamedreamer.com.tw/tankheroclient/getconfig.php"
        serverCfg.pushMessageUrl = "http://bigship-sing-web01.gamedreamer.com.tw/"

    elseif G_curPlatName() == "9016001" then
        serverCfg.allserver = {
            ru = {
                {name = "RU-001", userip = "bigship-ru-in.raygame1.com", ip = "bigship-ru-in.raygame1.com", port = "15001", zoneid = 1, domain = "/gucenter/", loginurl = "http://bigship-ru-in.raygame1.com/tank_rayapi/index.php/android3kwanlogin", payurl = "http://bigship-ru-in.raygame1.com/tank_rayapi/index.php/", orderurl = "http://bigship-ru-in.raygame1.com/tank_rayapi/index.php/"},
                
            },
            
        }
        serverCfg.allChatServer = {
        ru = {{name = "RU-001", ip = "bigship-ru-in.raygame1.com", port = 3001}, }}
        
        serverCfg.baseUrl = "http://bigship-ru-in.raygame1.com/gucenter/"
        serverCfg.serverTokenUrl = "getaccess_token.php"
        serverCfg.serverBindCountUrl = "bin_account.php"
        serverCfg.serverUpdatePwdUrl = "updatepwd.php"
        serverCfg.statisticsUrl = ""
        serverCfg.statisticsDir = "/gamemetrics/public/index.php/"
        serverCfg.clientErrLogUrl = ""
        serverCfg.clientErrLogDir = "/tank_client/index.php"
        serverCfg.payUrl = ""
        serverCfg.payDir = ""
        --feed图片
        serverCfg.feedPicUrl = ""
        serverCfg.feedPicDir = "/tankheroclient/feedPic/"
        serverCfg.feedGameUrl = ""
        serverCfg.feedGameDir = "/tankheroclient/tankHtml/tank.html"
        serverCfg.updateurl = ""
        serverCfg.facebookurl = "https://www.facebook.com/Super-Fleets-Community-1036048203083992/?ref=settings"
        serverCfg.bbsurl = ""
        serverCfg.discussurl = ""
        serverCfg.customerurl = ""
        serverCfg.svrCfgUrl = "http://bigship-ru-in.raygame1.com/tankheroclient/getconfig.php"
    end
    
end

function serverCfg:checkServerValid(k1, k2)
    if self.allserver[k1] ~= nil then
        for k, v in pairs(self.allserver[k1]) do
            if G_checkIsSameString(v.name, k2) == true then
                do return true end
            end
        end
    end
    return false
end

function serverCfg:getBestServer(key)
    print("要连哪个服务器", key, self.allserver[key])
    if G_getServerCfgFromHttp ~= nil then
        G_getServerCfgFromHttp(false)
    end
    
    --如果服务器列表配置了多个地区则需要根据玩家手机默认的语言来选择
    
    if SizeOfTable(serverCfg.allserver) > 1 then
        local str = G_getOSCurrentLanguage() --获取设备当前选择的语言
        if platCfg.platCfgDeviceLangToGameLang[str] ~= nil then
            str = platCfg.platCfgDeviceLangToGameLang[str]
            
            print("设备设置的语言", str)
        end
        if serverCfg.allserver[str] ~= nil then --默认的语言有配置服务器
            G_country = str
            key = str
            print("服务器变更为", key, self.allserver[key])
        end
        
    end
    
    if G_curPlatName() == "9014001" or G_curPlatName() == "9014002" or G_curPlatName() == "9014005" then
        key = "en"
    end
    for k, v in pairs(self.allserver[key]) do
        if v.isnew ~= nil and tostring(v.isnew) == "1" then
            do
                print("返回的是什么", key, v.name)
                return key..","..v.name
            end
        end
    end
end

function serverCfg:getServerInfo(country, name)
    for k, v in pairs(self.allserver[country]) do
        if v.name == name then
            do
                return v
            end
        end
    end
    return nil
end
