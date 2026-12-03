-- 福利折扣
acCwzjTab1=commonDialog:new()

function acCwzjTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self
    return nc
end

function acCwzjTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    G_ap("public/dockRefit/dockRefitImage2")
    G_ap("public/acQdzl/acQdzlImg1")
    self:initTableView()
    return self.bgLayer
end

-- 刷新选择的格子
function acCwzjTab1:refreshCell()
    local function callRefreshFun()
        self:refreshCell()
    end

    if self.midBkg then
        self.midBkg:removeFromParentAndCleanup(true)
        self.midBkg = nil
    end

    local acVo = acCwzjVoApi:getAcVo()
    local acCfg = acVo.acCfg
    local sy = G_VisibleSizeHeight- 80 - 312

    self.midBkg=G_addSp(self.bgLayer, ccp(G_SW*0.5, sy), "ac_cwzj_bkg2.jpg", {anchorCcp=ccp(0.5,1)})
    local mBkgH = G_getH(self.midBkg)
    local function clkCellFun1()
        acCwzjVoApi:openSelectGift(self.layerNum+1, 1, callRefreshFun)
    end
    local cellMid = 120
    -- right blue
    local px1 = G_SW-60
    local py1 = mBkgH-170
    local posList1 = {ccp(px1, py1), ccp(px1, py1-cellMid), ccp(px1, py1-cellMid*2)}
    self.cellList1={}
    for i=1,3 do
        local bkg = G_addSp(self.midBkg, posList1[i], "ac_cwzj_gzBkg11.png", {anchorCcp=ccp(0.5, 0.5)})
        local plusSp = G_addSp(bkg, ccp(G_getW(bkg)*0.5, G_getH(bkg)*0.5), "ac_cwzj_plus.png", {anchorCcp=ccp(0.5, 0.5), layerNum=self.layerNum, touchNum=5, callFun=clkCellFun1})
        local refreshSp = G_addSp(bkg, ccp(G_getW(bkg), 0), "ac_cwzj_refresh.png", {anchorCcp=ccp(0.5, 0.5), layerNum=self.layerNum, touchNum=5, callFun=clkCellFun1})
        local lb = G_addLb(bkg, ccp(G_getW(bkg)*0.5, 0), "", 20, {anchorCcp=ccp(0.5, 1)})

        local itemCfg,lastNum = acCwzjVoApi:getSelectItem(1, i)
        if itemCfg then
            local rd = FormatItem2(itemCfg.r)[1]
            G_addItem(bkg, self.layerNum, ccp(G_getW(bkg)*0.5, G_getH(bkg)*0.5), 70, rd, {anchorCcp=ccp(0.5,0.5), isShowNum=true})
            if itemCfg.lim then
                lb:setString(lastNum.."/"..itemCfg.lim)
                if lastNum<1 then
                    lb:setColor(ccc3(255,0,0))
                end
            end
            
            plusSp:setPositionX(99999)
        end
        self.cellList1[i] = {bkg, plusSp, icon, lb, refreshSp}
    end

    -- left purple
    local function clkCellFun2()
        acCwzjVoApi:openSelectGift(self.layerNum+1, 2, callRefreshFun)
    end
    local px2 = 60
    local py2 = mBkgH-170
    local posList2 = {ccp(px2, py2), ccp(px2, py2-cellMid), ccp(px2, py2-cellMid*2)}
    self.cellList2={}
    for i=1,3 do
        local bkg = G_addSp(self.midBkg, posList2[i], "ac_cwzj_gzBkg22.png", {anchorCcp=ccp(0.5, 0.5)})
        local plusSp = G_addSp(bkg, ccp(G_getW(bkg)*0.5, G_getH(bkg)*0.5), "ac_cwzj_plus.png", {anchorCcp=ccp(0.5, 0.5), layerNum=self.layerNum, touchNum=5, callFun=clkCellFun2})
        local refreshSp = G_addSp(bkg, ccp(G_getW(bkg), 0), "ac_cwzj_refresh.png", {anchorCcp=ccp(0.5, 0.5), layerNum=self.layerNum, touchNum=5, callFun=clkCellFun2})
        local lb = G_addLb(bkg, ccp(G_getW(bkg)*0.5, 0), "", 20, {anchorCcp=ccp(0.5, 1)})

        local itemCfg,lastNum = acCwzjVoApi:getSelectItem(2, i)
        if itemCfg then
            local rd = FormatItem2(itemCfg.r)[1]
            G_addItem(bkg, self.layerNum, ccp(G_getW(bkg)*0.5, G_getH(bkg)*0.5), 70, rd, {anchorCcp=ccp(0.5,0.5), isShowNum=true})
            if itemCfg.lim then
                lb:setString(lastNum.."/"..itemCfg.lim)
                if lastNum<1 then
                    lb:setColor(ccc3(255,0,0))
                end
            end
            plusSp:setPositionX(99999)
        end
        self.cellList2[i] = {bkg, plusSp, icon, lb, refreshSp}
    end

    -- top orange
    local function clkCellFun3()
        acCwzjVoApi:openSelectGift(self.layerNum+1, 3, callRefreshFun)
    end
    local px3 = G_SW*0.5
    local py3 = mBkgH-50
    local posList3 = {ccp(px3-cellMid, py3), ccp(px3, py3), ccp(px3+cellMid, py3)}
    self.cellList3={}
    for i=1,3 do
        local bkg = G_addSp(self.midBkg, posList3[i], "ac_cwzj_gzBkg33.png", {anchorCcp=ccp(0.5, 0.5)})
        local plusSp = G_addSp(bkg, ccp(G_getW(bkg)*0.5, G_getH(bkg)*0.5), "ac_cwzj_plus.png", {anchorCcp=ccp(0.5, 0.5), layerNum=self.layerNum, touchNum=5, callFun=clkCellFun3})
        local refreshSp = G_addSp(bkg, ccp(G_getW(bkg), 0), "ac_cwzj_refresh.png", {anchorCcp=ccp(0.5, 0.5), layerNum=self.layerNum, touchNum=5, callFun=clkCellFun3})
        local lb = G_addLb(bkg, ccp(G_getW(bkg)*0.5, 2), "", 20, {anchorCcp=ccp(0.5, 1)})

        local itemCfg,lastNum = acCwzjVoApi:getSelectItem(3, i)
        if itemCfg then
            local rd = FormatItem2(itemCfg.r)[1]
            G_addItem(bkg, self.layerNum, ccp(G_getW(bkg)*0.5, G_getH(bkg)*0.5), 70, rd, {anchorCcp=ccp(0.5,0.5), isShowNum=true})
            if itemCfg.lim then
                lb:setString(lastNum.."/"..itemCfg.lim)
                if lastNum<1 then
                    lb:setColor(ccc3(255,0,0))
                end
            end
            plusSp:setPositionX(99999)
        end
        self.cellList3[i] = {bkg, plusSp, icon, lb, refreshSp}
    end

    -- center
    self.cellPosTb = {}
    local cellPicTb={{2,0,3},{1,2,1},{3,0,2}}
    local mw = 103
    local px = G_SW*0.5-mw*2
    local py = mBkgH-82
    for i=1,3 do
        local sy = py-i*mw
        for j=1,3 do
        local sx = px+j*mw
            local bkg = G_addSp(self.midBkg, ccp(sx, sy), "ac_cwzj_gzBkg"..cellPicTb[i][j]..".png", {anchorCcp=ccp(0.5, 0.5)})
            table.insert(self.cellPosTb, ccp(sx, sy))
        end
    end

    -- bottom
    local costItem = FormatItem2(acCfg.lottery)[1]
    local hasNum = acCwzjVoApi:getCostItemNum()
    local btnY = 120
    local oneLb = G_addLb(self.midBkg, ccp(168,215+50), hasNum.."/"..costItem.num*acCfg.times[1], 20, {anchorCcp=ccp(0, 0.5)})
    local tenLb = G_addLb(self.midBkg, ccp(473,215+50), hasNum.."/"..costItem.num*acCfg.times[2], 20, {anchorCcp=ccp(0, 0.5)})
    if hasNum<costItem.num*acCfg.times[1] then
        oneLb:setColor(G_ColorRed)
    end
    if hasNum<costItem.num*acCfg.times[2] then
        tenLb:setColor(G_ColorRed)
    end

    local function oneCost()
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        
        hasNum = acCwzjVoApi:getCostItemNum()
        if hasNum < costItem.num then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage30104"),30)
            return
        end
        local canBuy,state = acCwzjVoApi:canBuyFun()
        if canBuy==false then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_cwzj_tab1_select_tips"..state),30)
            return
        end

        local function gsgcLotteryCallback(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                acVo:updateSpecialData(sData.data.cwzj)
                
                self.getRewardList = sData.data.cwzj.clintres
                self.glist = sData.data.cwzj.glist

                hasNum = acCwzjVoApi:getCostItemNum()
                oneLb:setString(hasNum.."/"..costItem.num*acCfg.times[1])
                tenLb:setString(hasNum.."/"..costItem.num*acCfg.times[2])

                self:playeTurnEff()
                G_dadian2("ac_cwzj_lottery1", 1)

                local orangeNum = 0
                for k,v in pairs(self.glist) do
                    if v==3 then
                        orangeNum = orangeNum + 1
                    end
                end
                G_dadian2("ac_cwzj_orange", orangeNum)
            end
        end
        socketHelper:cwzj_lottery(1, gsgcLotteryCallback)
    end
    G_addItem(self.midBkg, self.layerNum, ccp(165-2,215+50), 45, costItem, {anchorCcp=ccp(1,0.5), isNoBg=true})
    G_addBtn(self.midBkg, self.layerNum, ccp(170, 220), getlocal("ac_cwzj_cost_lb", {acCfg.times[1]}), "newUI_btn4.png", "newUI_btn4.png", oneCost, {anchorCcp=ccp(0.5, 0.5)})

    
    local function multiCost()
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        
        hasNum = acCwzjVoApi:getCostItemNum()
        if hasNum < costItem.num*acCfg.times[2] then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage30104"),30)
            return
        end

        local canBuy,state = acCwzjVoApi:canBuyFun()
        if canBuy==false then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_cwzj_tab1_select_tips"..state),30)
            return
        end

        local function gsgcLotteryCallback(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                acVo:updateSpecialData(sData.data.cwzj)
                
                self.getRewardList = sData.data.cwzj.clintres
                self.glist = sData.data.cwzj.glist
                hasNum = acCwzjVoApi:getCostItemNum()

                oneLb:setString(hasNum.."/"..costItem.num*acCfg.times[1])
                tenLb:setString(hasNum.."/"..costItem.num*acCfg.times[2])

                self:playeTurnEff()
                G_dadian2("ac_cwzj_lottery10", acCfg.times[2])

                local orangeNum = 0
                for k,v in pairs(self.glist) do
                    if v==3 then
                        orangeNum = orangeNum + 1
                    end
                end
                G_dadian2("ac_cwzj_orange", orangeNum)
            end
        end
        socketHelper:cwzj_lottery(acCfg.times[2], gsgcLotteryCallback)
    end
    G_addItem(self.midBkg, self.layerNum, ccp(470-2,215+50), 45, costItem, {anchorCcp=ccp(1,0.5), isNoBg=true})
    G_addBtn(self.midBkg, self.layerNum, ccp(480, 220), getlocal("ac_cwzj_cost_lb", {acCfg.times[2]}), "newUI_btn4.png", "newUI_btn4.png", multiCost, {anchorCcp=ccp(0.5, 0.5)})
end


function acCwzjTab1:refreshTop()
    if self.topBkg then
        self.topBkg:removeFromParentAndCleanup(true)
        self.topBkg = nil
    end

    local acVo = acCwzjVoApi:getAcVo()
    local acCfg = acVo.acCfg

    -- top
    local sy = G_VisibleSizeHeight- 80
    local cellData = acCfg.taskList1[1]
    local taskSchedule = acCwzjVoApi:getTaskSchedule(cellData.type, cellData.value)
    local taskNeed = cellData.value
    local taskStatus, leftTimes = acCwzjVoApi:getTaskStatus(cellData.type)
    local canDrawNum = math.floor(taskSchedule/taskNeed)
    local taskName = G_getTaskName(cellData.type, {taskSchedule,taskNeed, ""})

    self.topBkg = G_addSp(self.bgLayer, ccp(G_VisibleSizeWidth*0.5,sy), "ac_cwzj_topBkg.jpg", {anchorCcp=ccp(0.5, 1), childNum=1})
    local topBkg = self.topBkg
    G_addWrapLb(topBkg, ccp(45, 160), taskName, 18, 500, {anchorCcp=ccp(0, 1),lbType="left"})
    G_addWrapLb(topBkg, ccp(45, 130), getlocal("ac_cwzj_tab1_top_desc_first"), 18, 500, {anchorCcp=ccp(0, 1),lbType="left",fColor=ccc3(255,227,122)})

    local rd = FormatItem(cellData.r1, nil, true) or {}
    local itemW1 = 70
    local posXTb = G_getIconSequencePosx(1,100,45,#rd)
    for k,v in pairs(rd) do
        local showFangDaJing, touchPriority = G_checkItemIsShowFdj(v)
        G_addItem(topBkg, self.layerNum, ccp(posXTb[k],30), itemW1, v, {showFdj=showFangDaJing, touchNum=touchPriority, anchorCcp=ccp(0,0),touchNum=2,isShowNum=true})
    end

    local isDrawed = acVo.r and acVo.r[cellData.type]
    local rd2={}
    if isDrawed==nil and cellData.r2 then
        rd2 = FormatItem(cellData.r2, nil, true)
        local rdLen = #rd
        local posXTb = G_getIconSequencePosx(1,100,45,rdLen+#rd2)
        for k,v in pairs(rd2) do
            local showFangDaJing, touchPriority = G_checkItemIsShowFdj(v)
            local icon = G_addItem(topBkg, self.layerNum, ccp(posXTb[rdLen+k],30), itemW1, v, {showFdj=showFangDaJing, touchNum=touchPriority, anchorCcp=ccp(0,0),touchNum=2,isShowNum=true})
                local extraBg = G_addSp(icon, ccp(0, 100), "itemSmark_1.png", {anchorCcp=ccp(0, 1), childNum=2})
                local lb = G_addLb(extraBg, ccp(20,35), getlocal("ac_ftlb_shouci"), G_getLS(18,16), {anchorCcp=ccp(0.5,0.5)})
                lb:setRotation(-45)
        end
    end

    local function goBuyFun()
        local layerNum = self.layerNum
        self:close()
        G_goToDialog("gb", layerNum, true)
    end

    local function drawFun()
        local function requestCallBack(fn,data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                acCwzjVoApi:getAcVo():updateSpecialData(sData.data.cwzj)
                FormatItem2(sData.data.cwzj.reward, true, true)
                self:updateUI()
                G_dadian2("ac_cwzj_money", canDrawNum)
            end
        end
        socketHelper:cwzj_task(cellData.index, canDrawNum, nil, requestCallBack)
    end
    if canDrawNum>0 then
        G_addBtn(topBkg, self.layerNum, ccp(500, 60), getlocal("daily_scene_get"), "newUI_btn6.png", "newUI_btn6.png", drawFun, {anchorCcp=ccp(0.5, 0.5), childNum=10})
    else
        G_addBtn(topBkg, self.layerNum, ccp(500, 60), getlocal("recharge"), "newUI_btn4.png", "newUI_btn4.png", goBuyFun, {anchorCcp=ccp(0.5, 0.5), childNum=10})
    end
end

function acCwzjTab1:initTableView()
    self:refreshTop()

    -- log
    local function clickLogHandler()
        local function getReportLogCallback(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                if sData.data.log == nil or #sData.data.log == 0 then
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("plat_war_no_report"), 30)
                    do return end
                end
                
                local record = {}
                if sData.data.log then
                    for k, v in pairs(sData.data.log) do
                        if v[3] then
                            desc = getlocal("ac_cwzj_log_title", {v[3]})
                        end
                        reward = {}
                        if v[2] then
                            reward = FormatItem2(v[2])
                        end
                        
                        local colorTb = {nil, G_ColorYellowPro, nil}
                        table.insert(record, {award = reward, time = v[1], desc = desc, colorTb = colorTb})
                    end
                end
                local function sortFunc(a, b)
                    if a and b and a.time and b.time then
                        return tonumber(a.time) > tonumber(b.time)
                    end
                end
                table.sort(record, sortFunc)
                local recordCount = SizeOfTable(record)
                if recordCount == 0 then
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_huoxianmingjiang_log_tip0"), 30)
                    do return end
                end
                local function confirmHandler()
                end
                require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
                acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png", CCSizeMake(550, G_VisibleSizeHeight - 300), CCRect(130, 50, 1, 1), getlocal("activity_customLottery_RewardRecode"), record, false, self.layerNum + 1, confirmHandler, true, 10)
            end
        end
        socketHelper:cwzj_getlog(getReportLogCallback)
    end
    local sy = G_VisibleSizeHeight- 80 - 312
    local logBtn=G_addSp(self.bgLayer, ccp(50, sy-10), "ac_common_img2.png", {anchorCcp=ccp(0.5,1), layerNum=self.layerNum, touchNum=2, callFun=clickLogHandler, childNum=4})
    -- G_addLb(logBtn, ccp(G_getW(logBtn)*0.5, 0), getlocal("activity_bzdh_log"), G_getLS(20, 18), {anchorCcp=ccp(0.5, 1)})

    -- mid
    self:refreshCell()

    
end

function acCwzjTab1:playeTurnEff()
    if self.midBkg_eff then
        self.midBkg_eff:stopAllActions()
        self.midBkg_eff:removeFromParentAndCleanup(true)
        self.midBkg_eff = nil
    end
    self:removeForbidLayer()
    self.midBkg_eff=G_addSp(self.bgLayer, ccp(G_SW*0.5, G_getPy(self.midBkg)), "ac_cwzj_bkg2.jpg", {anchorCcp=ccp(0.5,1), opacity=0})

    local function startFun()
        table.remove(self.glist, 1)
        self:playeTurnEff()
    end

    local function showRewardFun()
        local function touchSp()
            if self ~= nil then
                if self.forbidSp then
                    self.forbidSp:stopAllActions()
                    self.forbidSp:removeFromParentAndCleanup(true)
                    self.forbidSp = nil
                end
                self:updateUI()
            end
        end
        self.forbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchSp)
        self.forbidSp:setContentSize(CCSizeMake(G_SW,G_SH))
        self.forbidSp:setAnchorPoint(ccp(0, 0))
        self.forbidSp:setPosition(ccp(0,0))
        self.forbidSp:setOpacity(255)
        self.forbidSp:setTouchPriority(-9999)
        self.bgLayer:addChild(self.forbidSp,30)
        local rwdBg = G_addSp(self.forbidSp, ccp(G_SW/2, G_SH/2), "acQdzl_rBg.png", {anchorCcp=ccp(0.5,0.5),childNum=8})
        G_addLb(rwdBg, ccp(G_getW(rwdBg)/2,G_getH(rwdBg)-50), getlocal("BossBattle_lookReward"), G_getLS(22,16), {fColor=ccc3(255,255,228),anchorCcp=ccp(0.5,0.5), childNum=1})
        -- G_addLb(rwdBg, ccp(G_getW(rwdBg)/2,G_getH(rwdBg)-85), getlocal("ac_cwzj_reward_desc"), G_getLS(18,16), {fColor=ccc3(227,191,108),anchorCcp=ccp(0.5,0.5), childNum=1})
        if self.getRewardList then
            local rwdTb = self.getRewardList
            local itemW = 80
            local itemS = 10
            local totalW,startY
            if #rwdTb > 5 then
                totalW = 5*(itemW+itemS)-itemS
                startY = 175
            else
                totalW = #rwdTb*(itemW+itemS)-itemS
                startY = 140
            end
            local startX = (G_getW(rwdBg) - totalW)/2 + itemW/2
            for k, v in pairs(rwdTb) do
                local tItem = G_addItem(rwdBg, self.layerNum, ccp(startX,startY), itemW, FormatItem(v)[1], {anchorCcp=ccp(0.5,0.5),touchNum=7, isShowNum=true, numSize=20})
                startX = startX + itemW + itemS
                if k % 5 == 0 then
                    startX = (G_getW(rwdBg) - totalW)/2 + itemW/2
                    startY = startY - itemW - itemS
                end
                -- if k == 1 then
                --     G_addRectFlicker(tItem,1.4,1.4)
                -- end
            end
            FormatItem2(self.getRewardList, true)
        end
    end
    local function overFun()
        self:stopAllAnimSpriteActions()
        self:removeForbidLayer()
        showRewardFun()
    end

    local function flyEffFun(posTb)
        -- 闪烁动画
        G_addOneEff(self.midBkg_eff, posTb, 5, "ac_cwzj_eff_xz", {delay = 0.2, childNum=10, callBack=function()
            if self.glist[1]==0 then
                -- 如果白色直接下一个
                startFun()
                return
            end
            -- 飞起动画
            local findEffSp = G_addOneEff(self.midBkg_eff, posTb, 10, "ac_cwzj_eff_"..self.glist[1].."_fly", {delay = 0.2, childNum=11, isOne = true, isblend = true, blendInfo = {GL_SRC_ALPHA, GL_ONE}})
            local targetSP = self["cellList"..self.glist[1]][2][1]
            local targetPosTb = ccp(G_getPx(targetSP), G_getPy(targetSP))
            -- 动画移动
            E_moveTo(findEffSp, targetPosTb, 0.8, function()
                -- 长条动画
                local ctEffSp = G_addOneEff(self.midBkg_eff, targetPosTb, 8, "ac_cwzj_eff_ct", {delay = 0.2, childNum=11, isOne = true, isblend = true, blendInfo = {GL_SRC_ALPHA, GL_ONE}})
                if self.glist[1]~=3 then
                    ctEffSp:setRotation(90)
                end
                -- 延迟0.5秒
                E_dealyFun(self.midBkg_eff, 2, function()

                    local tidx = #self.getRewardList-#self.glist+1
                    local targetItem = FormatItem(self.getRewardList[tidx])[1]
                    local tidx = acCwzjVoApi:getTargetIdx(self.glist[1], targetItem)
                    local targetSP = self["cellList"..self.glist[1]][tidx][1]
                    -- 弹出动画
                    G_addOneEff(self.midBkg_eff, ccp(G_getPx(targetSP), G_getPy(targetSP)), 10, "ac_cwzj_eff_tc", {delay = 0.2, childNum=10, callBack=function()
                        startFun()
                    end, isOne = true, isblend = true, blendInfo = {GL_SRC_ALPHA, GL_ONE}})
                end)
            end)
        end, isOne = true, isblend = true, blendInfo = {GL_SRC_ALPHA, GL_ONE}})
    end

    local playLimit = math.random(5,6)
    local function flashEffFun()
        playLimit= playLimit - 1
        local randomNum = math.random(1, 9)
        local posTb = self.cellPosTb[randomNum]
        G_addOneEff(self.midBkg_eff, posTb, 5, "ac_cwzj_eff_fk", {delay = 0.08, childNum=10, callBack=function()
            if playLimit<1 then
                flyEffFun(posTb)
            elseif playLimit==1 then
                -- {2,0,3},{1,2,1},{3,0,2}
                local ptb = {2, 8}
                if self.glist[1]==1 then
                    ptb = {4,6}
                elseif self.glist[1]==2 then
                    ptb = {1,5,9}
                elseif self.glist[1]==3 then
                    ptb = {3, 7}
                end
                -- 从对应的颜色格子里面随机一个位置作为最后的结束
                flyEffFun(self.cellPosTb[ ptb[math.random(1, #ptb)] ])
            else
                flashEffFun()
            end
        end, isOne = true, isblend = true, blendInfo = {GL_SRC_ALPHA, GL_ONE}})
    end

    if #self.glist>0 then
        self:addForbidLayer(overFun)
        flashEffFun()
    else
        overFun()
    end
    
end

function acCwzjTab1:addForbidLayer(touchCallBack)
    local function touch()
       self:stopAllAnimSpriteActions()
       if touchCallBack then
            touchCallBack()
       end
    end
    if self.forbidLayer == nil then
        self.forbidLayer=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touch)
        self.forbidLayer:setTouchPriority(-(self.layerNum-1)*20-8)
        self.forbidLayer:setContentSize(G_VisibleSize)
        self.forbidLayer:setOpacity(0)
        self.forbidLayer:setPosition(getCenterPoint(self.bgLayer))
        self.bgLayer:addChild(self.forbidLayer,10);
    end
end

function acCwzjTab1:stopAllAnimSpriteActions()
    if self.midBkg_eff then
        self.midBkg_eff:stopAllActions()
        self.midBkg_eff:removeFromParentAndCleanup(true)
        self.midBkg_eff = nil
    end
end

function acCwzjTab1:removeForbidLayer()
    self:stopAllAnimSpriteActions()
    if self.forbidLayer then
        self.forbidLayer:removeFromParentAndCleanup(true)
        self.forbidLayer = nil
    end
end

function acCwzjTab1:tick() 
end

function acCwzjTab1:updateUI()
    self:refreshTop()
    self:refreshCell()
end

function acCwzjTab1:dispose()
    G_rp("public/dockRefit/dockRefitImage2")
    G_rp("public/acQdzl/acQdzlImg1")
    self.layerNum = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

