-- 天天欢庆（感恩节版本）
acTthqDialog_Thanksgiving=commonDialog:new()

function acTthqDialog_Thanksgiving:new(layerNum,refreshCallFunc )
    local nc={}
    setmetatable(nc, self)
    nc.dayIdx = 1
    self.__index=self
    self.refreshCallFunc=refreshCallFunc
    self.layerNum = layerNum
    G_ap("public/acTthq/acTthq_Thanksgiving")
    G_ap("public/acTthq/acTthq_Thanksgiving2")
    -- G_ap("public/acTthq/acTthq_Thanksgiving3")
    -- G_ap("public/acTthq/acTthq_Thanksgiving4")
    -- G_ap("public/acTthq/acTthq_Thanksgiving5")
    G_ap("public/acTthq/acTthq_Thanksgiving6")
    G_ap("public/acTthq/acTthq_Thanksgiving7")
    return nc
end 

function acTthqDialog_Thanksgiving:initTableView()
    self:initTopContent()
    local function realSwitchSubTab(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.tthq then
            acTthqVoApi:updateData(sData.data.tthq)
            self:initMainContent()
            local function initWarAirShip(fn,data)
                local ret,sData = base:checkServerData(data)
                if ret == true and sData.data.userairship then
                    require("luascript/script/game/gamemodel/warAirShip/warAirShipVoApi")
                    warAirShipVoApi:initData(sData.data.userairship)
                end
            end
            socketHelper:getAllNeedModuleData2(initWarAirShip,{})
        end
    end
    socketHelper:ac_tthq_refresh(realSwitchSubTab)
end

-- 背景、活动时间以及i
function acTthqDialog_Thanksgiving:initTopContent()
    local vo=acTthqVoApi:getAcVo()
    local cfg=vo.acCfg

    local bkgstr = "public/acTthq/ac_tthq_Thanksgiving_bkg.jpg"
    if  vo.appear == 5 then 
        bkgstr = "public/acTthq/ac_tthq_Chr_bkg.jpg"
    elseif vo.appear == 6 then 
        bkgstr = "public/acTthq/ac_tthq_Spr_bkg.jpg"
    elseif vo.appear == 7 then
        bkgstr = "public/acTthq/ac_tthq_SpringOut_bkg.jpg"
    elseif vo.appear == 8 then
        bkgstr = "public/acTthq/ac_tthq_FHJ_bkg.jpg"
    elseif vo.appear == 9 then
        bkgstr = "public/acTthq/ac_tthq_WY_bkg.jpg"
    elseif vo.appear == 10 then
        bkgstr = "public/acTthq/ac_tthq_DW_bkg.jpg"
    elseif vo.appear == 11 then
        bkgstr = "public/acTthq/ac_tthq_DW2_bkg.jpg"
    elseif vo.appear == 12 then
        bkgstr = "public/acTthq/ac_tthq_XR_bkg.jpg"
    elseif vo.appear == 13 then
        bkgstr = "public/acTthq/ac_tthq_JSZLG_bkg.jpg"
    elseif vo.appear >= 14 then
        bkgstr = "public/acTthq/ac_tthq_v"..vo.appear.."_bkg.jpg"
    end
    -- 背景
    self.contentBkg = G_addSp_noPlist(self.bgLayer, bkgstr, ccp(G_SW/2,G_SH-80), {anchorCcp=ccp(0.5,1), childNum=1})
    if vo and (vo.version == 56 or vo.version == 57) then
        self.contentBkg:setPositionY(G_SH-70)
    end
    -- 活动时间 i
    local timebg=G_addScale9Sp(self.bgLayer, ccp(G_SW / 2, G_SH - 80), "BlackAlphaBg.png", CCRect(1,1,1,1), CCSizeMake(G_SW , 75), {anchorCcp=ccp(0.5,1), childNum=2, opacity=0})
    local timeLb1,timeLb2 = G_addAcTime(timebg, vo.st, vo.acEt, ccp(G_getW(timebg)/2, G_getH(timebg) - 5), {anchorCcp=ccp(0.5,1), type=1, fsize=22, childNum=1})
    timeLb1:setColor(G_attributeColor)
    timeLb2:setColor(G_attributeColor)
    G_addInfoBtn(timebg, self.layerNum+1, ccp(G_getW(timebg) - 35, G_getH(timebg)/2), 2, "ac_tthq2_info",{touchNum=9, scale=1, childNum=3})

    local contentBkgH = G_getH(self.contentBkg)
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    local sy = 0
    local btnPosCfg = {
        ccp(495.5, G_SH - 716.5 + sy), -- 1
        ccp(176, G_SH - 670.5 + sy),-- 2
        ccp(483.5, G_SH - 582 + sy),-- 3
        ccp(210, G_SH - 527 + sy),-- 4
        ccp(495, G_SH - 412.5 + sy),-- 5
        ccp(146, G_SH - 369 + sy),-- 6
        ccp(361.5, G_SH - 233.5 + sy) -- 7
    }
    if vo.appear == 5 then
        btnPosCfg = {
            ccp(124, 389.5 ), -- 1
            ccp(288, 392.5),-- 2
            ccp(467, 452),-- 3
            ccp(322, 513.5),-- 4
            ccp(403.5, 654),-- 5
            ccp(217.5, 652.5),-- 6
            ccp(289.5, 842.5) -- 7
        }
    elseif vo.appear == 6 then
        btnPosCfg = {
            ccp(117, 444 ), -- 1
            ccp(328, 457),-- 2
            ccp(529, 456),-- 3
            ccp(173, 620),-- 4
            ccp(465.5, 678),-- 5
            ccp(230.5, 783.5),-- 6
            ccp(364.5, 898.5) -- 7
        }
    elseif vo.appear == 7 then
        local sy71 = 80
        btnPosCfg = {
            ccp(210, contentBkgH-647+sy71), -- 1
            ccp(477, contentBkgH-608+sy71),-- 2
            ccp(208, contentBkgH-456+sy71),-- 3
            ccp(472, contentBkgH-426+sy71),-- 4
            ccp(360, contentBkgH-244+sy71),-- 5
        }
    elseif vo.appear == 8 then
        btnPosCfg = {
            ccp(214, 369.5), -- 1
            ccp(486.5, 377),-- 2
            ccp(157, 528),-- 3
            ccp(465, 577),-- 4
            ccp(138.5, 705),-- 5
            ccp(504, 759),-- 6
            ccp(280, 865.5) -- 7
        }
    elseif vo.appear == 9 then
        btnPosCfg = {
            ccp(214, 369.5), -- 1
            ccp(486.5, 377),-- 2
            ccp(157, 528),-- 3
            ccp(465, 577),-- 4
            ccp(138.5, 705),-- 5
            ccp(504, 759),-- 6
            ccp(280, 865.5) -- 7
        }
    elseif vo.appear == 10 then
        btnPosCfg = {
            ccp(332, 360), -- 1
            ccp(467, 467),-- 2
            ccp(254, 516),-- 3
            ccp(480, 610),-- 4
            ccp(197, 658),-- 5
            ccp(309, 791),-- 6
        }
        if G_isIPad(1,2) == 1 then
            btnPosCfg = {
                ccp(332, 420), -- 1
                ccp(467, 527),-- 2
                ccp(254, 576),-- 3
                ccp(480, 670),-- 4
                ccp(197, 718),-- 5
                ccp(309, 851),-- 6
            }
        end
    elseif vo.appear == 11 then
        btnPosCfg = {
            ccp(534.5, 481), -- 1
            ccp(303, 374),-- 2
            ccp(132, 475),-- 3
            ccp(374, 594),-- 4
            ccp(143.5, 701.5),-- 5
            ccp(405.5, 823),-- 6
        }
    elseif vo.appear == 12 then
        btnPosCfg = {
            ccp(273, 318), -- 1
            ccp(495, 391),-- 2
            ccp(209, 469),-- 3
            ccp(435, 537),-- 4
            ccp(182, 666),-- 5
            ccp(469, 730),-- 6
            ccp(275, 878) -- 7
        }
        if G_isIPad(1,2) == 1 then
            btnPosCfg = {
                ccp(273, 388), -- 1
                ccp(495, 461),-- 2
                ccp(209, 519),-- 3
                ccp(435, 587),-- 4
                ccp(182, 706),-- 5
                ccp(469, 770),-- 6
                ccp(275, 898) -- 7
            }
        end
    elseif vo.appear == 13 then
        btnPosCfg = {
            ccp(134.5, 271), -- 1
            ccp(327.5, 253),-- 2
            ccp(511.5, 337.5),-- 3
            ccp(154.5, 461.5),-- 4
            ccp(447, 538),-- 5
            ccp(188, 677.5),-- 6
            ccp(346.5, 842.5) -- 7
        }
        if G_isIPad(1,2) == 1 then
            btnPosCfg = {
                ccp(134.5, 401), -- 1
                ccp(327.5, 413),-- 2
                ccp(511.5, 467.5),-- 3
                ccp(154.5, 591.5),-- 4
                ccp(447, 668),-- 5
                ccp(188, 807.5),-- 6
                ccp(346.5, 952.5) -- 7
            }
        end
    elseif vo.appear == 14 then
        btnPosCfg = {
            ccp(219, 410.5), -- 1
            ccp(448, 480),-- 2
            ccp(173.5, 554),-- 3
            ccp(448, 632),-- 4
            ccp(164, 700.5),-- 5
            ccp(478.5, 787.5),-- 6
            ccp(269, 902) -- 7
        }
    elseif vo.appear == 15 then
        btnPosCfg = {
            ccp(184, 391.5), -- 1
            ccp(444.5, 400),-- 2
            ccp(176, 579),-- 3
            ccp(445.5, 582),-- 4
            ccp(188.5, 763.5),-- 5
            ccp(466, 764),-- 6
            ccp(324.5, 912.5) -- 7
        }
    elseif vo.appear == 16 then
        btnPosCfg = {
            ccp(543.5, 439.5), -- 1
            ccp(420, 389.5),-- 2
            ccp(284, 367.5),-- 3
            ccp(237.5, 493),-- 4
            ccp(98.5, 572.5),-- 5
            ccp(227, 703),-- 6
            ccp(361.5, 819.5) -- 7
        }
    elseif vo.appear == 17 then
        btnPosCfg = {
            ccp(543.5, 439.5), -- 1
            ccp(420, 389.5),-- 2
            ccp(284, 367.5),-- 3
            ccp(237.5, 493),-- 4
            ccp(98.5, 572.5),-- 5
            ccp(227, 703),-- 6
            ccp(361.5, 819.5) -- 7
        }
    end       

    self.btnPosCfg = btnPosCfg
    local sy = 40
    self.effPosCfg = {
        ccp(125, 25-sy),
        ccp(92, 22-sy),
        ccp(96, 22-sy),
        ccp(153, 38-sy),
        ccp(124, 55-sy),
        ccp(192, 64-sy),
        ccp(202, 58-sy),
    }
    if vo.appear == 5 then
        self.effPosCfg = {
            ccp(60, 20),
            ccp(70,30),
            ccp(70, 20),
            ccp(80,40),
            ccp(80, 30),
            ccp(80, 30),
            ccp(150, 30),
        }
    elseif vo.appear == 6 then
        self.effPosCfg = {
            ccp(100, 30),
            ccp(60,110),
            ccp(70, 110),
            ccp(140,50),
            ccp(160, 30),
            ccp(160, 20),
            ccp(250, 10),
        }
    elseif vo.appear == 7 then
        local sy7 = 40
        self.effPosCfg = {
            ccp(110, 35-sy7),
            ccp(92, 65-sy7),
            ccp(120, 22-sy7),
            ccp(153, 58-sy7),
            ccp(194, 20-sy7),
        }
    elseif vo.appear == 8 then
        self.effPosCfg = {
            ccp(88, 88),
            ccp(75, 82),
            ccp(90, 96),
            ccp(93,91),
            ccp(101, 101),
            ccp(77, 77),
            ccp(125, 90),
        }
    elseif vo.appear == 9 then
        self.effPosCfg = {
            ccp(88, 88),
            ccp(75, 82),
            ccp(90, 96),
            ccp(93,91),
            ccp(101, 101),
            ccp(77, 77),
            ccp(125, 90),
        }
    elseif vo.appear == 10 then
        self.effPosCfg = {
            ccp(113, 95),
            ccp(110, 93.5),
            ccp(111, 96),
            ccp(111.5,98.5),
            ccp(116, 93.5),
            ccp(128,135),
        }
    elseif vo.appear == 11 then
        self.effPosCfg = {
            ccp(113, 95),
            ccp(110, 93.5),
            ccp(111, 96),
            ccp(111.5,98.5),
            ccp(116, 93.5),
            ccp(128,135),
        }
    elseif vo.appear == 12 then
        self.effPosCfg = {
            ccp(88, 88),
            ccp(75, 82),
            ccp(90, 96),
            ccp(93,91),
            ccp(101, 101),
            ccp(77, 77),
            ccp(125, 90),
        }
    elseif vo.appear == 13 then
        self.effPosCfg = {
            ccp(89.5, 67.5),
            ccp(89.5, 68),
            ccp(124, 59),
            ccp(149, 70),
            ccp(197, 84),
            ccp(210, 96),
            ccp(329, 104),
        }
    end
    local sy1 = 0
    self.lbBgPosCfg = {
        ccp(125, 30-sy1),
        ccp(92, 26-sy1),
        ccp(96, 28-sy1),
        ccp(153, 42-sy1),
        ccp(124, 40-sy1),
        ccp(192, 48-sy1),
        ccp(202, 42-sy1),
    }
    if vo.appear == 5 then
        self.lbBgPosCfg = {
            ccp(60, 20),
            ccp(70,30),
            ccp(70, 20),
            ccp(80,40),
            ccp(80, 30),
            ccp(80, 30),
            ccp(150, 30),
        }
    elseif vo.appear == 6 then
        self.lbBgPosCfg = {
            ccp(100, 30),
            ccp(70,50),
            ccp(70, 80),
            ccp(160,70),
            ccp(140, 40),
            ccp(160, 40),
            ccp(210, 70),
        }
    elseif vo.appear == 7 then
        self.lbBgPosCfg = {
            ccp(95, 38),
            ccp(102, 30),
            ccp(124, 30),
            ccp(150,48),
            ccp(179, 40),
        }
    elseif vo.appear == 8 then
        self.lbBgPosCfg = {
            ccp(55, 60),
            ccp(50,45),
            ccp(77, 55),
            ccp(58,65),
            ccp(100, 60),
            ccp(53, 40),
            ccp(72, 48),
        }
        self.lbBgRotCfg = {
            12,
            2,
            -16,
            17,
            -31,
            0,
            -10
        }
    elseif vo.appear == 9 then
        self.lbBgPosCfg = {
            ccp(55, 60),
            ccp(50,45),
            ccp(77, 55),
            ccp(58,65),
            ccp(100, 60),
            ccp(53, 40),
            ccp(72, 48),
        }
        self.lbBgRotCfg = {
            12,
            2,
            -16,
            17,
            -31,
            0,
            -10
        }
    elseif vo.appear == 10 then
        self.lbBgPosCfg = {
            ccp(80, 20),
            ccp(85,10),
            ccp(100, 20),
            ccp(90,15),
            ccp(100, 10),
            ccp(120, 35),
        }
    elseif vo.appear == 11 then
        self.lbBgPosCfg = {
            ccp(80, 0),
            ccp(85,10),
            ccp(100, 20),
            ccp(90,15),
            ccp(100, 10),
            ccp(120, 35),
        }
    elseif vo.appear == 12 then
        self.lbBgPosCfg = {
            ccp(80, 0),
            ccp(95,10),
            ccp(105, 10),
            ccp(100,15),
            ccp(120, 10),
            ccp(130, 20),
            ccp(150, 20),
        }
    elseif vo.appear == 13 then
        self.lbBgPosCfg = {
            ccp(86.5, 12),
            ccp(89.5,12),
            ccp(126, 12),
            ccp(145,12),
            ccp(208, 17),
            ccp(199, 21),
            ccp(343, 17),
        }
    elseif vo.appear == 14 then
        self.lbBgPosCfg = {
            ccp(87, 30),
            ccp(102, 30),
            ccp(111, 31),
            ccp(110, 35),
            ccp(115, 37),
            ccp(115, 35),
            ccp(139, 40),
        }
    elseif vo.appear == 15 then
        self.lbBgPosCfg = {
            ccp(52, 11),
            ccp(110, 13),
            ccp(80, 10),
            ccp(100, 12),
            ccp(85, 13),
            ccp(100, 20),
            ccp(125, 30),
        }
    elseif vo.appear == 16 then
        self.lbBgPosCfg = {
            ccp(52, 11),
            ccp(110, 13),
            ccp(80, 10),
            ccp(100, 12),
            ccp(85, 13),
            ccp(100, 20),
            ccp(125, 30),
        }
    elseif vo.appear == 17 then
        self.lbBgPosCfg = {
            ccp(52, 11),
            ccp(110, 13),
            ccp(80, 10),
            ccp(100, 12),
            ccp(85, 13),
            ccp(100, 20),
            ccp(125, 30),
        }
    end
end

function acTthqDialog_Thanksgiving:initMainContent()

    local vo=acTthqVoApi:getAcVo()
    -- 当前是第几天
    if self:checkCanReward() then
        self.dayIdx = vo.p + 1 
    else
        self.dayIdx = vo.p
    end

    self:initRewardTv()

    self.btnTb = {}
    self.arrowTb = {}
    local btnCount = SizeOfTable(self.btnPosCfg)
    for i = 1, btnCount, 1 do
        local btnStr = "ac_tthq_day"..i.."1.png" -- 未领取的状态
        local gotBtnStr = "ac_tthq_day"..i.."2.png" -- 已经领取的状态
        if vo.appear == 5 then
            btnStr = "ac_tthq_day_v5_"..i..".png" -- 未领取的状态
            gotBtnStr = "ac_tthq_day_v5_"..i..".png" -- 已经领取的状态
        elseif vo.appear == 6 then
            btnStr = "ac_tthq_day_v6_"..i..".png" -- 未领取的状态
            gotBtnStr = "ac_tthq_day_v6_"..i..".png" -- 已经领取的状态
        elseif vo.appear == 7 then
            btnStr = "ac_tthq_day_v7_"..i..".png" -- 未领取的状态
            gotBtnStr = "ac_tthq_day_v7_"..i..".png" -- 已经领取的状态
        elseif vo.appear == 8 then
            btnStr = "ac_tthq_day_v8_"..i..".png" -- 未领取的状态
            gotBtnStr = "ac_tthq_day_v8_"..i..".png" -- 已经领取的状态
        elseif vo.appear == 9 then
            btnStr = "ac_tthq_day_v9_"..i..".png" -- 未领取的状态
            gotBtnStr = "ac_tthq_day_v9_"..i..".png" -- 已经领取的状态
        elseif vo.appear == 10 then
            btnStr = "ac_tthq_day_v10_"..i..".png" -- 未领取的状态
            gotBtnStr = "ac_tthq_day_v10_"..i..".png" -- 已经领取的状态
        elseif vo.appear == 11 then
            btnStr = "ac_tthq_day_v11_"..i..".png" -- 未领取的状态
            gotBtnStr = "ac_tthq_day_v11_"..i..".png" -- 已经领取的状态
        elseif vo.appear == 12 then
            btnStr = "ac_tthq_day_v12_"..i..".png" -- 未领取的状态
            gotBtnStr = "ac_tthq_day_v12_"..i..".png" -- 已经领取的状态
        elseif vo.appear >= 13 then
            btnStr = "ac_tthq_day_v"..vo.appear.."_"..i..".png" -- 未领取的状态
            gotBtnStr = "ac_tthq_day_v"..vo.appear.."_"..i..".png" -- 已经领取的状态
        end


        local function btnTouch(tag)
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            self.dayIdx = tag
            -- if self.rewardTv then
            --     self.rewardTv:reloadData()
            -- end
            self:dayBtnClick(tag)

            -- 领奖的逻辑
            local rewardSatus = self:getRewardStatus(i)
            if rewardSatus == 1 then
                self:getReward()
            end
        end

        local btn_got = G_addSp(self.contentBkg, self.btnPosCfg[i], gotBtnStr, {anchorCcp=ccp(0.5, 0.5), childNum=3})
        local touchItem = G_addBtn(self.contentBkg, self.layerNum, self.btnPosCfg[i], "", btnStr, btnStr, btnTouch, {anchorCcp=ccp(0.5, 0.5), tag=i, childNum=2, touchNum=1})
        btn_got:setOpacity(0)
        touchItem:setOpacity(0)
        if G_isIPad(1,2) == 1 then
            btn_got:setScale(0.8)
            touchItem:setScale(0.8)
        end

        -- 第{1}天
        local titleBg 
        if vo.appear == 5 and i == 7 then
            titleBg = G_addSp(btn_got, self.lbBgPosCfg[i], "ac_tthq_day7bg_v5.png", {anchorCcp=ccp(0.5, 1), childNum=1})
        elseif vo.appear == 7 then
            titleBg = G_addSp(btn_got, self.lbBgPosCfg[i], "ac_tthq_txtBg.png", {anchorCcp=ccp(0.5, 1), childNum=1})
        else
            titleBg = G_addScale9Sp(btn_got, self.lbBgPosCfg[i], "ac_tthq_txtBg.png", CCRect(80,15,1,1), CCSizeMake(220, 30), {anchorCcp=ccp(0.5, 1), childNum=1, opacity=180})
        end
        if vo.appear == 8 or vo.appear == 9 then
            titleBg:setRotation(self.lbBgRotCfg[i]);
            titleBg:setOpacity(0);
        end
        -- if vo.appear == 10 then
        --     titleBg:setOpacity(0)
        -- end
        local dayLb = G_addWrapLb(titleBg, getCenterPoint(titleBg), getlocal("ac_tthq2_everyTimes", {i}), G_getLS(20,16), 90, {anchorCcp=ccp(0.5,0.5), childNum=1})
        if vo.appear == 5 and i == 7 then
            dayLb:setPositionX(dayLb:getPositionX() + 10)
            dayLb:setPositionY(dayLb:getPositionY() + 5)
        end
        
        if rewardSatus == 1 then
            -- dayLb:setColor(G_ColorBlack)
            dayLb:setColor(G_ColorWhite)
        else
            -- dayLb:setColor(G_ColorBlack)
            dayLb:setColor(G_ColorWhite)
        end

        local btnArrow = G_addSp(titleBg, ccp(dayLb:getPositionX() - G_getW(dayLb)/2 - 10, G_getH(titleBg)/2), "newUI_tech_arrow.png", {anchorCcp=ccp(1, 0.5), childNum=1})
        btnArrow:setOpacity(0)
        table.insert(self.arrowTb, btnArrow)
        if self.dayIdx == i and vo.appear ~= 8 and vo.appear ~= 9 then
            btnArrow:setOpacity(255)
        end
        if vo.appear == 16 or vo.appear == 17 then
            titleBg:setVisible(false)
            dayLb:setVisible(false)
        end
        self.btnTb[i] = {btnCommon=touchItem, btnGot=btn_got, dayLb=dayLb}
    end

    if vo.appear == 8 or vo.appear == 9 then
        local xian = G_addSp(self.contentBkg,ccp(330.5, 693),"ac_tthq_xian_v8.png",{anchorCcp=ccp(0.5, 0.5), childNum=4})
        xian:setOpacity(255)
    end

    self:updateBtnShow()
end

function acTthqDialog_Thanksgiving:dayBtnClick(tag)
    self:showRewardList(tag)
    local vo=acTthqVoApi:getAcVo()
    local cfg=vo.acCfg
    local totalDayCount = SizeOfTable(cfg.giftList)

    if tag > totalDayCount then
        if self.titleLb and tolua.cast(self.titleLb, "CCLabelTTF") then
            self.titleLb:removeFromParentAndCleanup(true)
            self.titleLb = nil
        end

        if self.tvBg and tolua.cast(self.tvBg, "LuaCCSprite") then
            self.tvBg:removeFromParentAndCleanup(true)
            self.tvBg = nil
        end
    else
        if self.titleLb then
            self.titleLb:setString(getlocal("ac_tthq2_everyTimes", {tag}))
        end
    end

    for j = 1, #self.arrowTb, 1 do
        if j == tag then
            self.arrowTb[j]:setOpacity(255)
            -- self.arrowTb[j]:setOpacity(0)
        else
            self.arrowTb[j]:setOpacity(0)
        end
    end
end 

-- 更新各个盘子的显示状态
function acTthqDialog_Thanksgiving:updateBtnShow()
    local vo=acTthqVoApi:getAcVo()
    for k, v in pairs(self.btnTb) do
        local rewardSatus = self:getRewardStatus(k)
        if rewardSatus == 0 then
            v.btnCommon:setOpacity(255)
            v.btnGot:setOpacity(0)
        elseif rewardSatus == 1 then -- 可领取的特效
            v.btnCommon:setOpacity(255)
            v.btnGot:setOpacity(0)
        elseif rewardSatus == 2 then
            v.btnCommon:setOpacity(0)
            v.btnGot:setOpacity(255)
            if vo.appear == 5 or vo.appear >= 6 then
                v.btnGot:setColor(G_ColorGray2)  
            end
        end
        local btnTag = v.btnCommon:getTag()
        if rewardSatus == 1 then
            -- v.dayLb:setColor(G_ColorBlack)
            v.dayLb:setColor(G_ColorWhite)
            if vo.appear == 6 or vo.appear == 13 then
               self:addRewardEff2(v.btnGot, btnTag, k)
            elseif vo.appear == 8 or vo.appear == 9 then
                self:addRewardEff3(v.btnGot, btnTag, k)
            elseif vo.appear == 10 then
                self:addRewardEff4(v.btnGot,btnTag,k)
            elseif vo.appear == 11 then
                -- self:addRewardEff4(v.btnGot,btnTag,k)
            elseif vo.appear == 12 then
                self:addRewardEff5(v.btnGot,btnTag,k)
            elseif vo.appear == 14 then
                self:addRewardEff6(v.btnGot,btnTag,k)
            elseif vo.appear == 15 then
                self:addRewardEff7(v.btnGot,btnTag,k)
            elseif vo.appear == 16 or vo.appear == 17 then
                self:addRewardEff8(v.btnGot,btnTag,k,v.btnCommon)
            else
                self:addRewardEff(v.btnGot, btnTag)
            end
        else
            -- v.dayLb:setColor(G_ColorBlack)
            v.dayLb:setColor(G_ColorWhite)
            self:removeRewardEff(v.btnGot,k)
        end
    end
end

-- 可领取特效
function acTthqDialog_Thanksgiving:addRewardEff(parent, btnTag)
    local vo=acTthqVoApi:getAcVo()
    if parent:getChildByTag(100) ~= nil then
        do return end
    end
    local effSp 
    if vo.appear == 4 then
        effSp = G_addOneEff(parent, self.effPosCfg[btnTag], 10, "ac_tthq_eff_", {delay = 0.1, childNum=2})
    elseif vo.appear == 5 then
        effSp = G_addOneEff(parent, self.effPosCfg[btnTag], 10, "ac_tthq_v5eff_", {delay = 0.1, childNum=2,isblend=false})
    elseif vo.appear == 7 then
        effSp = G_addOneEff(parent, self.effPosCfg[btnTag], 9, "ac_tthq_v7eff_", {delay = 0.1, childNum=2,isblend=false, startIdx=0})
    -- elseif vo.appear == 8 then
    --     effSp = G_addOneEff(parent, self.effPosCfg[btnTag], 9, "ac_tthq_v7eff_", {delay = 0.1, childNum=2,isblend=false, startIdx=0})
    end
    effSp:setScale(G_getW(parent)/G_getW(effSp))
    effSp:setAnchorPoint(ccp(0.5, 0))
    G_setBlendFunc(effSp, GL_SRC_ALPHA, GL_ONE)
    effSp:setTag(100)
end

-- 因为周冰加一个添加特效的方法 
function acTthqDialog_Thanksgiving:addRewardEff2(parent, btnTag, idx)
    local vo=acTthqVoApi:getAcVo()
    if parent:getChildByTag(100) ~= nil then
        do return end
    end
    local scalexTb = {0.5, 0.4, 0.4, 0.65, 0.7, 0.75, 1.2}
    local scaleyTb = {0.65, 0.9, 0.9, 0.65, 0.7, 0.75, 1}
    if vo.appear == 13 then
        scalexTb = {0.45, 0.45, 0.55, 0.65, 0.71, 0.85, 1}
        scaleyTb = {0.65, 0.65, 0.55, 0.65, 0.71, 0.85, 1}
    end
    local effSp 
    if vo.appear == 6 then
        effSp = G_addOneEff(parent, self.effPosCfg[btnTag], 10, "ac_tthq_v6eff_", {delay = 0.1, childNum=2,isblend=false, scaleX=scalexTb[idx], scaleY=scaleyTb[idx]})
        effSp:setScale(G_getW(parent)/G_getW(effSp))
        effSp:setAnchorPoint(ccp(0.5, 0))
        G_setBlendFunc(effSp, GL_SRC_ALPHA, GL_ONE)
        effSp:setTag(100)
    elseif vo.appear == 13 then
        effSp = G_addOneEff(parent, self.effPosCfg[btnTag], 9, "ac_tthq_v13eff_", {delay = 0.1, childNum=2,isblend=false, scaleX=scalexTb[idx], scaleY=scaleyTb[idx], startIdx=0})
        effSp:setAnchorPoint(ccp(0.5, 0.5))
        effSp:setTag(100)
    end
end

function acTthqDialog_Thanksgiving:addRewardEff3(parent, btnTag, idx)
    local vo=acTthqVoApi:getAcVo()
    if parent:getChildByTag(100) ~= nil then
        do return end
    end
    local effSp
    if vo.appear == 8 or vo.appear == 9 then
        if idx == 7 then
            effSp = G_addOneEff(parent, self.effPosCfg[btnTag], 9, "ac_tthq_v8eff7_", {delay = 0.1, childNum=2,isblend=false, startIdx=0})
        else
            effSp = G_addOneEff(parent, self.effPosCfg[btnTag], 9, "ac_tthq_v8eff_", {delay = 0.1, childNum=2,isblend=false, startIdx=0})
            effSp:setRotation(self.lbBgRotCfg[idx])
        end
    end
    effSp:setTag(100)
end

function acTthqDialog_Thanksgiving:addRewardEff4(parent, btnTag, idx)
    local vo=acTthqVoApi:getAcVo()
    if parent:getChildByTag(100) ~= nil and parent:getChildByTag(200) ~= nil then
        do return end
    end
    local effSp
    local effSp2
    if vo.appear == 10 then
        effSp = G_addOneEff(parent, self.effPosCfg[btnTag], 9, "ac_tthq_v10eff_", {delay = 0.1, childNum=2,isblend=false, startIdx=0})
        effSp2 = G_addOneEff(parent, ccp(self.effPosCfg[btnTag].x,self.effPosCfg[btnTag].y-70), 9, "ac_tthq_v10eff2_", {delay = 0.1, childNum=0,isblend=false, startIdx=0})
        if idx == 6 then
            effSp:setScale(1)
            effSp2:setPosition(self.effPosCfg[btnTag].x,self.effPosCfg[btnTag].y-100)
        else
            effSp:setScale(0.9)
        end
        effSp:setTag(100)
        effSp2:setTag(200)
        local move1 = CCMoveBy:create(1,CCPointMake(0,3))
        local move2 = CCMoveBy:create(1,CCPointMake(0,-3))
        local moveSeq = CCSequence:createWithTwoActions(move1,move2)
        local rot1 = CCRotateTo:create(0.5, -0.5)
        local rot2 = CCRotateTo:create(0.5, 0.5)
        local rot3 = CCRotateTo:create(0.5, -1)
        local rot4 = CCRotateTo:create(0.5, 0.5)
        local rotArr = CCArray:create()
        rotArr:addObject(rot1)
        rotArr:addObject(rot2)
        rotArr:addObject(rot3)
        rotArr:addObject(rot4)
        local rotSeq = CCSequence:create(rotArr)
        local spArr = CCArray:create()
        spArr:addObject(moveSeq)
        spArr:addObject(rotSeq)
        local spawn = CCSpawn:create(spArr)
        local action = CCRepeatForever:create(spawn)
        self.btnTb[idx].btnCommon:runAction(action)
    end
end

function acTthqDialog_Thanksgiving:addRewardEff5(parent, btnTag, idx)
    local vo=acTthqVoApi:getAcVo()
    if parent:getChildByTag(100) ~= nil then
        do return end
    end
    local scalexTb = {0.55, 0.65, 0.7, 0.7, 0.85, 0.9, 1}
    local scaleyTb = {0.55, 0.65, 0.7, 0.7, 0.85, 0.9, 1}
    local effSp 
    if vo.appear == 12 then
        effSp = G_addOneEff(parent, ccp(0,0), 10, "ac_tthq_v12eff_", {delay = 0.1, childNum=2,isblend=false, scaleX=scalexTb[idx], scaleY=scaleyTb[idx]})
    end
    effSp:setScale(G_getW(parent)/G_getW(effSp))
    if G_isIPad(1,2) == 1 then
        effSp:setScale(G_getW(parent)/G_getW(effSp)*0.8)
    end
    effSp:setAnchorPoint(ccp(0, 0))
    G_setBlendFunc(effSp, GL_SRC_ALPHA, GL_ONE)
    effSp:setTag(100)
end

function acTthqDialog_Thanksgiving:addRewardEff6(parent, btnTag, idx)
    local vo=acTthqVoApi:getAcVo()
    if parent:getChildByTag(100) ~= nil or parent:getChildByTag(101) ~= nil or parent:getChildByTag(102) ~= nil or parent:getChildByTag(103) ~= nil or parent:getChildByTag(104) ~= nil  or parent:getChildByTag(105) ~= nil then
        do return end
    end
    local scaleTb1 = {0.5, 0.5, 0.6, 0.7, 0.8, 0.8, 1}
    local effPosTb1 = {ccp(92.5, 15), ccp(92, 15), ccp(104, 20), ccp(100, 20), ccp(115, 20), ccp(119, 20), ccp(155, 20)}
    local scaleTb2 = {0.72, 0.88, 0.88, 0.88, 0.88, 0.9, 1}
    local effPosTb2 = {ccp(94, 15), ccp(126, 13), ccp(129, 25), ccp(129, 25), ccp(135, 30), ccp(135, 30), ccp(170, 40)}
    -- 光效
    G_addOneEff(parent, effPosTb1[idx], 9, "ac_tthq14_lightEff", {delay = 0.1, childNum=1,isblend=false, scale=scaleTb1[idx], anchorCcp=ccp(0.5, 0)})
    -- 水波
    G_addOneEff(parent, effPosTb2[idx], 9, "ac_tthq14_waterEff", {delay = 0.1, childNum=1,isblend=false, scale=scaleTb1[idx], anchorCcp=ccp(0.5, 1)})
end

-- 2022啤酒节
function acTthqDialog_Thanksgiving:addRewardEff7(parent, btnTag, idx)
    local vo=acTthqVoApi:getAcVo()
    if parent:getChildByTag(100) ~= nil then
        do return end
    end
    local scaleTb_glow = {0.5, 0.75, 0.75, 0.75, 0.75, 0.85, 1}
    local scaleTb_bSmall = {0.9, 0.85, 0.85, 0.85, 0.85, 0.9, 1} -- 小酒泡缩放
    local scaleTb_glow2 = {1, 1, 0.9, 1, 1, 1, 1.1}

    local effPosTb_glow = {ccp(32.5, 59.5), ccp(77, 85), ccp(87.5, 62.5), ccp(83.5, 86), ccp(86, 84), ccp(100.5, 107.5), ccp(122, 122.5)}
    local effPosTb_bBig = {nil, ccp(60, 93), nil, ccp(71, 102), ccp(113.5, 98), ccp(135, 110), ccp(163.5, 128.5)}
    local effPosTb_bSmall = {ccp(31, 75), ccp(88, 71), ccp(77.5, 51.5), ccp(88, 71.5), ccp(60, 75.5), ccp(107.5, 77.5), ccp(131, 87.5)}
    local effPosTb_glow2 = {ccp(32, 45), ccp(88.5, 42), ccp(75.5, 26.5), ccp(86, 41), ccp(61, 45.5), ccp(106, 48.5), ccp(130.5, 49)}
    -- glow
    G_addOneEff(parent, effPosTb_glow[idx], 9, "ac_tthq15_glow1", {delay = 0.1, childNum=1,isblend=false, scale=scaleTb_glow[idx], anchorCcp=ccp(0.5, 0.5), tag=100})
    -- 大酒泡
    if effPosTb_bBig[idx] then
        G_addOneEff(parent, effPosTb_bBig[idx], 9, "ac_tthq15_bBig", {delay = 0.1, childNum=1,isblend=false, scale=1, anchorCcp=ccp(0.5, 0.5), tag=101})
    end
    -- 小酒泡
    G_addOneEff(parent, effPosTb_bSmall[idx], 9, "ac_tthq15_bSmall", {delay = 0.1, childNum=1,isblend=false, scale=scaleTb_bSmall[idx], anchorCcp=ccp(0.5, 0.5), tag=102})

    -- glow2
    G_addOneEff(parent, effPosTb_glow2[idx], 9, "ac_tthq15_glow2", {delay = 0.1, childNum=1,isblend=false, scale=scaleTb_glow2[idx], anchorCcp=ccp(0.5, 0.5), tag=103})
    if idx == 6 then
        G_addOneEff(parent, ccp(64, 87.5), 9, "ac_tthq15_bSmall", {delay = 0.1, childNum=1,isblend=false, scale=0.9, anchorCcp=ccp(0.5, 0.5), tag=104})
        G_addOneEff(parent, ccp(63, 57.5), 9, "ac_tthq15_glow2", {delay = 0.1, childNum=1,isblend=false, scaleX=0.95, scaleY=1, anchorCcp=ccp(0.5, 0.5), tag=105})
    elseif idx == 7 then
        G_addOneEff(parent, ccp(81, 94), 9, "ac_tthq15_bSmall", {delay = 0.1, childNum=1,isblend=false, scale=1, anchorCcp=ccp(0.5, 0.5), tag=104})
        G_addOneEff(parent, ccp(82.5, 56), 9, "ac_tthq15_glow2", {delay = 0.1, childNum=1,isblend=false, scaleX=1.05, scaleX=0.75, anchorCcp=ccp(0.5, 0.5), tag=105})
    end

end

function acTthqDialog_Thanksgiving:addRewardEff8(parent,btnTab,idx,parent2)
    local vo=acTthqVoApi:getAcVo()
    if parent:getChildByTag(100) ~= nil then
        do return end
    end
    local sizeTb = {0.65,0.7,0.8,0.8,0.9,0.9,1}

    local posTb = {
        ccp(-23,-10),
        ccp(-8,-10),
        ccp(-18,-10),
        ccp(-15,-10),
        ccp(-17,-10),
        ccp(-19,-10),
        ccp(-19,-10),
    }
    local anchor = ccp(0,0)
    local effSp = G_addOneEff(parent,posTb[idx],10,"ac_tthq_v16_eff",{anchorCcp=anchor,delay=0.1,blendInfo={GL_SRC_ALPHA,GL_ONE},scale=sizeTb[idx],tag=100})
    local move1 = CCMoveBy:create(0.5,CCPointMake(0,5))
    local move2 = CCMoveBy:create(0.5,CCPointMake(0,-5))
    local seq = CCSequence:createWithTwoActions(move1,move2)
    local rep = CCRepeatForever:create(seq)
    parent2:runAction(rep)
end

function acTthqDialog_Thanksgiving:removeRewardEff(parent,idx)
    if parent:getChildByTag(100) ~= nil then
        local effSp = parent:getChildByTag(100)
        effSp:removeFromParentAndCleanup(true)
    end
    if parent:getChildByTag(200) ~= nil then
        local effSp = parent:getChildByTag(200)
        effSp:removeFromParentAndCleanup(true)
    end

    for i = 101, 105, 1 do
        local sp = parent:getChildByTag(i)
        if sp ~= nil and tolua.cast(sp, "CCSprite") then
            sp:removeFromParentAndCleanup(true)
        end 
    end
    self.btnTb[idx].btnCommon:stopAllActions()
end

function acTthqDialog_Thanksgiving:initRewardTv()
    self.tvH = 110
    local vo=acTthqVoApi:getAcVo()
    -- 背景
    local tvbgstr = "ac_tthq_previewBg.png"
    if vo.appear == 5 then
        tvbgstr = "ac_tthq_previewBg_v5.png"
    elseif vo.appear == 6 then
        tvbgstr = "ac_tthq_previewBg_v6.png"
    elseif vo.appear == 7 then
        tvbgstr = "ac_tthq_previewBg_v7.png"
    elseif vo.appear == 8 then
        tvbgstr = "ac_tthq_previewBg_v8.png"
    elseif vo.appear == 9 then
        tvbgstr = "ac_tthq_previewBg_v9.png"
    elseif vo.appear == 10 then
        tvbgstr = "ac_tthq_previewBg_v10.png"
    elseif vo.appear == 11 or vo.appear == 13  then
        tvbgstr = "ac_tthq_previewBg_v11.png"
    elseif vo.appear == 12 then
        tvbgstr = "ac_tthq_previewBg_v12.png"
    elseif vo.appear >= 14 then
        tvbgstr = "ac_tthq_previewBg_v"..vo.appear..".png"
    end
    local tvBg = G_addSp(self.bgLayer, ccp(G_SW/2, 0), tvbgstr, {anchorCcp=ccp(0.5, 0), childNum=2})
    self.tvBg = tvBg
    self.titleLb = G_addLb(tvBg, ccp(G_getW(tvBg)/2, G_getH(tvBg) - 2), getlocal("ac_tthq2_everyTimes", {self.dayIdx}), G_getLS(20,16), {anchorCcp=ccp(0.5, 1), childNum=1})
    self:showRewardList(self.dayIdx)

    do return end
    -- 奖励展示的横向的tv
    -- local function callback(...)
    --     return self:eventHandler(...)
    -- end
    -- local hd = LuaEventHandler:createHandler(callback)
    -- rewardTv = LuaCCTableView:createHorizontalWithEventHandler(hd, CCSizeMake(G_getW(tvBg), self.tvH), nil)
    -- rewardTv:setPosition(ccp(0, 0))
    -- rewardTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    -- tvBg:addChild(rewardTv, 1)
    -- rewardTv:setMaxDisToBottomOrTop(50)
    -- self.rewardTv = rewardTv
end

function acTthqDialog_Thanksgiving:showRewardList(dayIdx)
    if self.rewardBg and tolua.cast(self.rewardBg, "LuaCCScale9Sprite") then
        self.rewardBg:removeFromParentAndCleanup(true)
        self.rewardBg = nil
    end
    local rewards = self:getShowRewardCfg(dayIdx)
    if rewards == nil then
        do return end
    end
    self.rewardBg=G_addScale9Sp(self.bgLayer, ccp(0, 0), "BlackAlphaBg.png", CCRect(9,9,1,1), CCSizeMake(G_SW, self.tvH), {anchorCcp=ccp(0, 0), childNum=3, opacity=0})
    local iconSize = 80
    local spaceW = 20
    local rewards = self:getShowRewardCfg(dayIdx)
    local itemCount = SizeOfTable(rewards)
    local beginPosX = (G_SW - itemCount * iconSize - spaceW * (itemCount - 1))/2

    if rewards then
        local iconY = self.tvH/2
        for k, item in pairs(rewards) do
            local icon,iconScale = G_getItemIcon(item,80,true,self.layerNum)
            icon:setTouchPriority(-(self.layerNum-1)*20-3)
            icon:setAnchorPoint(ccp(0,0.5))
            icon:setPosition(ccp(beginPosX + (k - 1) * (iconSize + spaceW), iconY))
            self.rewardBg:addChild(icon)

            if item.type=="p" then
                G_showPropDetail2(item.key,icon,nil,nil,self.layerNum+1,88,-326)
            end

            local numLabel = GetTTFLabel("x"..FormatNumber(item.num), 20/iconScale)
            numLabel:setAnchorPoint(ccp(1, 0))
            numLabel:setPosition(icon:getContentSize().width - 10, 5)
            icon:addChild(numLabel, 1)
        end
    end
end

function acTthqDialog_Thanksgiving:getShowRewardCfg(dayIdx)
    local vo=acTthqVoApi:getAcVo()
    local cfg=vo.acCfg

    local rewards 
    local dayCfg = cfg.giftList[dayIdx]
    if dayCfg then
        rewards = FormatItem(dayCfg.r, nil, true)
    end
    return rewards
end

function acTthqDialog_Thanksgiving:eventHandler(handler, fn, index, cel)
    local iconSize = 80
    local spaceW = 20
    local beginPosX = 20

    if fn == "numberOfCellsInTableView" then
        return 1
    elseif fn == "tableCellSizeForIndex" then
        local tmpSize
        tmpSize = CCSizeMake(5 * (iconSize + spaceW) + 40, self.tvH)
        return tmpSize
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        -- 需要展示的奖励（对应当前的天数）
        local rewards = self:getShowRewardCfg()
        if rewards then
            local iconY = self.tvH/2
            for k, item in pairs(rewards) do
                local icon,iconScale = G_getItemIcon(item,80,true,self.layerNum)
                icon:setTouchPriority(-(self.layerNum-1)*20-3)
                icon:setAnchorPoint(ccp(0,0.5))
                icon:setPosition(ccp(beginPosX + (k - 1) * (iconSize + spaceW), iconY))
                cell:addChild(icon)

                if item.type=="p" then
                    G_showPropDetail2(item.key,icon,nil,nil,self.layerNum+1,88,-326)
                end

                local numLabel = GetTTFLabel("x"..FormatNumber(item.num), 20/iconScale)
                numLabel:setAnchorPoint(ccp(1, 0))
                numLabel:setPosition(icon:getContentSize().width - 10, 5)
                icon:addChild(numLabel, 1)
            end
        end

        return cell
    elseif fn == "ccTouchBegan" then
        return true
    elseif fn == "ccTouchMoved" then
    elseif fn == "ccTouchEnded" then
    end
end

-- 今天是否可以领奖
function acTthqDialog_Thanksgiving:checkCanReward()
    local vo=acTthqVoApi:getAcVo()
    if vo.last<G_getWeeTs(base.serverTime) then
        return true
    else
        return false
    end
end

-- 是否已经领过奖励
function acTthqDialog_Thanksgiving:checkHasReward(dayIdx)
    local vo=acTthqVoApi:getAcVo()
    if vo.p>=dayIdx then
        return true
    else
        return false
    end
end

-- 某天奖励的领取状态
function acTthqDialog_Thanksgiving:getRewardStatus(dayIdx)
    local status = 0 -- 0 不可领取 1 可领取 2 领取过
    local vo=acTthqVoApi:getAcVo()
    if vo.p >= dayIdx then -- 领取过了
        status = 2
    else
        if dayIdx == vo.p + 1 and self:checkCanReward() then
            status = 1
        else
            status = 0
        end
    end
    return status
end

function acTthqDialog_Thanksgiving:updateUI()
    if G_checkCanRrefreshAfterRequest(self) == false then
        return
    end
    self:updateBtnShow()
    if self.refreshCallFunc then
        self.refreshCallFunc()
    end
end

-- 领奖
function acTthqDialog_Thanksgiving:getReward()
    local vo=acTthqVoApi:getAcVo()
    local function getCallback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            acTthqVoApi:updateData(sData.data.tthq)
            self:updateUI()
            if sData.data.tthq.reward then
                local rewardTb = FormatItem(sData.data.tthq.reward,nil,true)
                for k,v in pairs(rewardTb) do
                    if v.type == "aum" then
                    else
                        G_addPlayerAward(v.type,v.key,v.id,v.num)
                    end
                end
                G_showRewardTip(rewardTb, true)
            end
            self:dayBtnClick(self.dayIdx + 1)
            -- 领取几次  打点
            G_dadian2("tthq_rewardTimes_"..vo.p,1)
        end
    end 
    socketHelper:ac_tthq_get(getCallback)
end

function acTthqDialog_Thanksgiving:dispose()
    G_rp("public/acTthq/acTthq_Thanksgiving")
    G_rp("public/acTthq/acTthq_Thanksgiving2")
    -- G_rp("public/acTthq/acTthq_Thanksgiving3")
    -- G_rp("public/acTthq/acTthq_Thanksgiving4")
    -- G_ap("public/acTthq/acTthq_Thanksgiving5")
    G_rp("public/acTthq/acTthq_Thanksgiving6")
    G_rj("public/acTthq/ac_tthq_JSZLG_bkg.jpg")
    -- self.rewardTv = nil
    self.btnPosCfg = nil
    self.dayIdx = nil
    self.btnTb = nil
    self.arrowTb = nil
    self.tvH = nil
    self.contentBkg = nil
    self.btnPosCfg = nil
    self.effPosCfg = nil
    self.effPosCfg2 = nil
    self.titleLb = nil
    self.tvBg = nil
    if self.refreshCallFunc then
        self.refreshCallFunc()
    end
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end