-- 活动 组件拓展 主界面
zjtzDialog=commonDialog:new()

function zjtzDialog:new()
    local nc={}

    setmetatable(nc,self)
    self.__index=self

    self.sIdx = 1
    self.tabIdx = 1
    self.showUnlockEff = false
    self.oldInfo = nil
    self.arrowSpTb = {}
    self.lightSpTb = {{}, {}, {}, {}, {}, {}}
    G_ap("public/tactical/zjtz_main")
    G_ap("public/tactical/zjtz_eff")
    G_ap("public/tactical/zjtz_eff2")
    return nc
end

function zjtzDialog:initTableView()

    self.panelLineBg:setVisible(false)

    G_addSp_noPlist(self.bgLayer, "public/tactical/zjtz_main_bkg.jpg", ccp(G_SW/2,G_SH-75), {anchorCcp=ccp(0.5,1), childNum=0})
    G_addSp_noPlist(self.bgLayer, "public/tactical/zjtz_main_bkg2.jpg", ccp(G_SW/2,0), {anchorCcp=ccp(0.5,0), childNum=0})

    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-35, G_SH-110), 6, "zjtz_main_info_")
    
    self.sIdx = zjtzVoApi:getCurLevelUpIdx()

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd=LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW, G_SH),nil)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(0,0)
    -- self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.bgLayer:addChild(self.tv,2)


end

function zjtzDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(G_SW, G_SH)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        self:initTop(cell)
        self:initBottom(cell)

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

function zjtzDialog:initTop(bkg)
    local function clkFun(a,b,tag)
        if self.tabIdx==1 then
            return
        end
        tag = tonumber(tag)
        if self.sIdx~=tag then
            self.sIdx = tag
            self.oldInfo = nil
            self:refreshUI()
        end
    end
    local addH = G_SH+400
    local posTb = { ccp(457, addH-580), ccp(540, addH-763), ccp(457, addH-953), ccp(183, addH-953), ccp(102, addH-763), ccp(183, addH-580)}
    local posTb_ipad = { ccp(102, addH-580), ccp(250, addH-580), ccp(400, addH-580), ccp(550, addH-580), ccp(102, addH-780), ccp(540, addH-780)}
    local curLvUpIdx = zjtzVoApi:getCurLevelUpIdx()
    for i=1,6 do
        local curInfo = tacticalVoApi:getTacticalVoByPos(i)
        local curLv = curInfo:getZjtzLv()
        local curQuality = curInfo:getZjtzQuality()
        local sp = G_addSp(bkg, G_isIPad(posTb_ipad[i], posTb[i]), "zjtz_fdq.png", {anchorCcp=ccp(0.5,0.5), childNum=2, layerNum=self.layerNum, touchNum=2, callFun=clkFun, tag=i})
        local sw = G_getW(sp)
        local sh = G_getH(sp)
        G_addSp(sp, G_getC(sp), "zjtz_num"..i..".png", {anchorCcp=ccp(0.5,0.5)})
        G_addLb(sp, ccp(sw*0.5, 15), G_LV()..curLv, 22, {anchorCcp=ccp(0.5,1)})

        if self.tabIdx==1 and curLvUpIdx==i and curLv<SizeOfTable(componentUpCfg.lvup) then
            zjtzVoApi:playerEff(sp, 10, "zjtz_eff_lg")
        elseif self.tabIdx==2 and self.sIdx==i then
            G_addSp(sp, G_getC(sp), "zjtz_fdq_select.png", {anchorCcp=ccp(0.5,0.5)})
        else
            G_addSp(sp, G_getC(sp), "zjtz_fdq_mask.png", {anchorCcp=ccp(0.5,0.5)})
        end

        for j=1,5 do
            self.lightSpTb[i][j] = G_addSp(sp, ccp(sw*0.5-32+(j-1)*16, sh), "zjtz_nl"..(j<=curQuality and 1 or 2)..".png", {anchorCcp=ccp(0.5,1)})
        end
    end

    local function gmFun()
        tacticalVoApi:showZjtzGz(self.layerNum+1)
    end
    local gmSp = G_addSp(bkg, ccp(G_SW*0.5, addH-763), "zjtz_btn3.png", {anchorCcp=ccp(0.5,0.5), childNum=2, layerNum=self.layerNum, touchNum=2, callFun=gmFun})
    local gw = G_getW(gmSp)
    local gh = G_getH(gmSp)
    G_addLb(gmSp, ccp(gw*0.5, gh*0.5+5), getlocal("zjtz_gm"), G_getLS(25, 20), {anchorCcp=ccp(0.5,0)})
    G_addWrapLb(gmSp, ccp(0, gh*0.5-5), getlocal("zjtz_zqd", {zjtzVoApi:getQd_total()}), 20, gw, {anchorCcp=ccp(0,1), fColor=ccc3(43,57,109), lbType="center"})
    local _x, _xx, getIdxTb = zjtzVoApi:getQd_gz()
    if SizeOfTable(getIdxTb)>0 then
        zjtzVoApi:playerEff(gmSp, 10, "zjtz_eff_gm")
    end
end

function zjtzDialog:initBottom(bkg)
    local curInfo = tacticalVoApi:getTacticalVoByPos(self.sIdx)
    local curLv = curInfo:getZjtzLv()
    local curQuality = curInfo:getZjtzQuality()
    local curStar = curInfo:getZjtzStar()
    local curRankUpIdx = curInfo:getZjtzIdx()
    local hxTb = curInfo:getZjtzTb()
    local hasUnlocItemNum = tacticalVoApi:getPropNumByType(FormatItem(componentUpCfg.produceprop)[1].key)

    local function tabFun(a,b,tag)
        tag = tonumber(tag)
        if self.tabIdx~=tag then
            self.tabIdx = tag
            self.sIdx = zjtzVoApi:getCurLevelUpIdx()
            self.oldInfo = nil
            self:refreshUI()
        end
    end
    local sy = 470
    local tabSp1 = G_addSp(bkg, ccp(G_SW*0.5-5, sy), "zjtz_tab"..(self.tabIdx==1 and 1 or 2)..".png", {anchorCcp=ccp(1,1), childNum=2, layerNum=self.layerNum, touchNum=2, callFun=tabFun, tag=1})
    G_addLb(tabSp1, G_getC(tabSp1), getlocal("zjtz_tab1"), 20, {anchorCcp=ccp(0.5,0.5)})

    local tabSp2 = G_addSp(bkg, ccp(G_SW*0.5+5, sy), "zjtz_tab"..(self.tabIdx==2 and 1 or 2)..".png", {anchorCcp=ccp(0,1), childNum=2, layerNum=self.layerNum, touchNum=2, callFun=tabFun, tag=2})
    G_addLb(tabSp2, G_getC(tabSp2), getlocal("zjtz_tab2"), 20, {anchorCcp=ccp(0.5,0.5)})

    sy = sy - 88
    local titleSp = G_addSp(bkg, ccp(G_SW*0.5, sy), "zjtz_title_bkg.png", {anchorCcp=ccp(0.5,0.5)})
    G_addLb(titleSp, G_getC(titleSp), getlocal("zjtz_sxjc", {self.sIdx}), 20, {anchorCcp=ccp(0.5,0.5)})

    local function cellFun(a,b,tag)
        tag = tonumber(tag)
        local unlockQuality = componentUpCfg.Amplifier[self.sIdx].rankup[tag]
        -- 未解锁
        if curRankUpIdx<unlockQuality then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("zjtz_unlock_pos",{unlockQuality/10}),30)
            return
        else
            if hxTb[tag]==nil then
                -- 未拥有
                local costNum = componentUpCfg.Amplifier[self.sIdx].cost[#hxTb+1]
                local function requestCallBack(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),30)
                        self.showMakeEff = true
                        self:refreshUI()
                    end
                end

                local function sureFun()
                    if costNum>hasUnlocItemNum then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage9033",{unlockQuality}),30)
                        return
                    end
                    socketHelper:component_produceamp(self.sIdx, requestCallBack)
                end
                -- smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureFun,getlocal("dialog_title_prompt"),getlocal("zjtz_tips_sureMake", {costNum}),nil,self.layerNum+1,nil,nil,nilFun,getlocal("confirm"),getlocal("cancel"))

                local function clkFun()
                    sureFun()
                end
                tacticalVoApi:showZjtzJz(self.layerNum+1, clkFun, self.sIdx)
            else
                -- 显示芯片信息
                self:showChangePanel(tag)
            end
        end

    end
    local hasSxTb = {}
    sy = sy - 66
    local iw = 80

    local costNum = componentUpCfg.Amplifier[self.sIdx].cost[#hxTb+1]
    for i=1,12 do
        local sx = 10 + iw * i
        if i==5 or i==6 or i==7 or i==8 then
            sx = -20 + iw * (i-4)
        elseif i>8 then
            sx = 10 + iw * (i-8)
        end
        if i==5 or i==9 then
            sy = sy - iw + 10
        end
        local unlockQuality = componentUpCfg.Amplifier[self.sIdx].rankup[i]
        if curRankUpIdx<unlockQuality then
            local cellSp = G_addSp(bkg, ccp(sx, sy), "zjtz_xp_bkg2.png", {anchorCcp=ccp(0.5,0.5), childNum=2, layerNum=self.layerNum, touchNum=2, callFun=cellFun, tag=i, scale=0.7})
            G_addSp(cellSp, G_getC(cellSp), "zjtz_lock.png", {anchorCcp=ccp(0.5,0.5)})
        else
            local cellSp = G_addSp(bkg, ccp(sx, sy), "zjtz_xp_bkg1.png", {anchorCcp=ccp(0.5,0.5), childNum=2, layerNum=self.layerNum, touchNum=2, callFun=cellFun, tag=i, scale=0.7})
            if hxTb[i]==nil then
                G_addSp(cellSp, G_getC(cellSp), "zjtz_plus.png", {anchorCcp=ccp(0.5,0.5), scale=1.4})
                G_addLb(cellSp, ccp(G_getW(cellSp)*0.5, 15), FormatNumber(hasUnlocItemNum).."/"..FormatNumber(costNum), 25, {anchorCcp=ccp(0.5,0), fColor=costNum>hasUnlocItemNum and G_ColorRed})
                if self.showUnlockEff==true then
                    local idxTb = zjtzVoApi:getCurUnlockIdxTb(self.sIdx)
                    for k,v in pairs(idxTb) do
                        if v==i then
                            zjtzVoApi:playerEff(cellSp, 10, "zjtz_eff_unlock", true)
                        end
                    end
                end
            else
                local zfqCfg = componentUpCfg.Amplifiertype[ hxTb[i] ]
                local zfqPic = tacticalVoApi:getZfqPic(hxTb[i])
                G_addSp(cellSp, G_getC(cellSp), zfqPic, {anchorCcp=ccp(0.5,0.5)})
                hasSxTb[zfqCfg.attribute] = (hasSxTb[zfqCfg.attribute] or 0) + math.min(zfqCfg.initial+zfqCfg.increase*curLv, zfqCfg.maxnum)

                if self.oldInfo then
                    local newInfo = tacticalVoApi:getTacticalVoByPos(self.sIdx)
                    local mIdx = zjtzVoApi:getChangeIdx(self.oldInfo, newInfo)
                    if i==mIdx then
                        zjtzVoApi:playerEff(cellSp, 10, "zjtz_eff_quality", true)
                    end
                end
            end
        end
    end
    self.showUnlockEff = false
    self.showMakeEff = false
    self.oldInfo = tacticalVoApi:getTacticalVoByPos(self.sIdx)

    if curRankUpIdx>0 then
        local qualityCfgTb = componentUpCfg.rankup[curRankUpIdx].attribute
        for k,v in pairs(qualityCfgTb) do
            hasSxTb[k] = (hasSxTb[k] or 0) + v
        end
    end

    local btnY = 66
    local function sxFun()
        local sxTb = zjtzVoApi:getQdByPos(self.sIdx)
        tacticalVoApi:showZjtzSx(self.layerNum+1, sxTb, self.sIdx)
    end
    local sxBtn = G_addSp(bkg, ccp(66, btnY), "zjtz_fdj.png", {anchorCcp=ccp(0.5,0.5), childNum=2, layerNum=self.layerNum, touchNum=2, callFun=sxFun})

    local function zzFun()
        tacticalVoApi:showZjtzZh(self.layerNum+1, function() self:refreshUI() end)
    end
    if zjtzVoApi:isShowBtnZz()==true then
        local zzBtn = G_addSp(bkg, ccp(G_SW-88, btnY+20), "zjtz_btn1.png", {anchorCcp=ccp(0.5,0.5), childNum=2, layerNum=self.layerNum, touchNum=2, callFun=zzFun})
        G_addLb(zzBtn, ccp(G_getW(zzBtn)*0.5, 5), getlocal("zjtz_zz"), G_getLS(20, 18), {anchorCcp=ccp(0.5,1)})
    end

    if self.tabIdx==1 then
        if curLv >= #componentUpCfg.lvup then
            G_addLb(bkg, ccp(G_SW*0.5,btnY), getlocal("zjtz_tips_levelup"), 22, {anchorCcp=ccp(0.5,0.5), fColor=G_ColorRed, lbType="center"})

            local nodeSp = CCNode:create()
            bkg:addChild(nodeSp)
            local sx = G_SW-135
            local sy = 300
            G_addLb(nodeSp, ccp(sx, sy), getlocal("zjtz_zfjb"), G_getLS(20, 18), {anchorCcp=ccp(0.5,0.5)})
            sy = sy - 36

            G_addWrapLb(nodeSp, ccp(sx, sy), G_LV()..curLv, 20, 80, {anchorCcp=ccp(0.5,0.5), lbType="center"})
            sy = sy - 36

            G_addLb(nodeSp, ccp(sx, sy), getlocal("zjtz_zfsz"), G_getLS(20, 18), {anchorCcp=ccp(0.5,0.5)})
            sy = sy - 36
            local curStr,curNum = tacticalVoApi:getLvSxByLv(curLv)
            G_addWrapLb(nodeSp, ccp(sx, sy), curStr, 20, 80, {anchorCcp=ccp(0.5,0.5), lbType="center"})
            return
        end
        local costTb = FormatItem(componentUpCfg.lvup[curLv+1].cost, true, true)
        local hasNum1 = tacticalVoApi:getExp()
        local hasNum2 = tacticalVoApi:getPropNumByType(costTb[2].key)
        local costItem1 = costTb[1]
        local costItem2 = costTb[2]
        local icon1 = G_addItem(bkg, self.layerNum, ccp(0,btnY+40), 40, costItem1, {anchorCcp=ccp(0,0.5), touchNum=2, isNoBg=true})
        local numLb1 = G_addLb(bkg, ccp(0,btnY+40), FormatNumber(hasNum1).."/"..FormatNumber(costItem1.num), 20, {anchorCcp=ccp(0,0.5)})
        local icon2 = G_addItem(bkg, self.layerNum, ccp(0,btnY+40), 40, costItem2, {anchorCcp=ccp(0,0.5), touchNum=2, isNoBg=true})
        local numLb2 = G_addLb(bkg, ccp(0,btnY+40), hasNum2.."/"..costItem2.num, 20, {anchorCcp=ccp(0,0.5)})

        local function lvFun()
            if hasNum1<costItem1.num or hasNum2<costItem2.num then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aiTroops_lb22"),30)
                return
            end

            local function requestCallBack(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("superEquip_upgrade_success"),30)
                    self:refreshUI()
                end
            end
            socketHelper:component_extupgrade(requestCallBack)
        end
        local lvBtn = G_addSp(bkg, ccp(G_SW*0.5, btnY), "zjtz_btn2.png", {anchorCcp=ccp(0.5,0.5), childNum=2, layerNum=self.layerNum, touchNum=2, callFun=lvFun})
        G_addLb(lvBtn, G_getC(lvBtn), getlocal("zjtz_btn_levelup"), G_getLS(20, 18), {anchorCcp=ccp(0.5,0.5)})

        local sx = (G_SW-40-G_getW(numLb1)-40-G_getW(numLb2))*0.5
        icon1:setPositionX(sx)
        numLb1:setPositionX(sx + 40)
        icon2:setPositionX(sx + 40 + G_getW(numLb1))
        numLb2:setPositionX(sx + 40 + G_getW(numLb1) + 40)

        if hasNum1<costItem1.num then
            numLb1:setColor(G_ColorRed)
        end
        if hasNum2<costItem2.num then
            numLb2:setColor(G_ColorRed)
        end

        local nodeSp = CCNode:create()
        bkg:addChild(nodeSp)

        local sx = G_SW-135
        local sy = 300
        G_addLb(nodeSp, ccp(sx, sy), getlocal("zjtz_zfjb"), G_getLS(20, 18), {anchorCcp=ccp(0.5,0.5)})
        sy = sy - 36

        G_addWrapLb(nodeSp, ccp(sx-60, sy), G_LV()..curLv, 20, 80, {anchorCcp=ccp(0.5,0.5), lbType="center"})
        G_addSp(nodeSp, ccp(sx, sy), "zjtz_arrow_right.png", {anchorCcp=ccp(0.5,0.5)})
        G_addWrapLb(nodeSp, ccp(sx+60, sy), G_LV()..(curLv+1), 20, 80, {anchorCcp=ccp(0.5,0.5), lbType="center"})
        sy = sy - 36

        G_addLb(nodeSp, ccp(sx, sy), getlocal("zjtz_zfsz"), G_getLS(20, 18), {anchorCcp=ccp(0.5,0.5)})
        sy = sy - 36
        local curStr,curNum = tacticalVoApi:getLvSxByLv(curLv)
        local nexStr,nextNum = tacticalVoApi:getLvSxByLv(curLv+1)
        G_addWrapLb(nodeSp, ccp(sx-60, sy), curStr, 20, 80, {anchorCcp=ccp(0.5,0.5), lbType="center"})
        G_addSp(nodeSp, ccp(sx, sy), "zjtz_arrow_right.png", {anchorCcp=ccp(0.5,0.5)})
        G_addWrapLb(nodeSp, ccp(sx+60, sy), nexStr, 20, 80, {anchorCcp=ccp(0.5,0.5), lbType="center", fColor=nextNum>curNum and G_ColorGreenNew})
    else
        if curRankUpIdx >= #componentUpCfg.rankup then
            G_addWrapLb(bkg, ccp(G_SW*0.5,btnY), getlocal("zjtz_tips_quality"), 22, 500, {anchorCcp=ccp(0.5,0.5), fColor=G_ColorRed, lbType="center"})

            local nodeSp = CCNode:create()
            bkg:addChild(nodeSp)

            local sx = G_SW-135
            local sy = 300
            if G_getLS(2,1)==1 then
                G_addWrapLb(nodeSp, ccp(sx, sy), getlocal("zjtz_dccrl"), G_getLS(20, 18), 260, {anchorCcp=ccp(0.5,0.5)})
            else
                G_addLb(nodeSp, ccp(sx, sy), getlocal("zjtz_dccrl"), G_getLS(20, 18), {anchorCcp=ccp(0.5,0.5)})
            end
            sy = sy - 36

            local addX=25
            local curTb = tacticalVoApi:getLvSxByQuality(curRankUpIdx)
            for k,v in pairs(curTb) do
                local nameStr = getlocal("property_"..k)
                local curValue = zjtzVoApi:getEffectValueStr(k, v or 0)
                G_addLb(nodeSp, ccp(sx-38+addX, sy), nameStr, G_getLS(20,18), {anchorCcp=ccp(1,0.5)})
                G_addWrapLb(nodeSp, ccp(sx+addX, sy), curValue, 18, 60, {anchorCcp=ccp(0.5,0.5), lbType="center"})
                sy = sy - 36
            end
            return
        end
        local costTb = FormatItem(componentUpCfg.rankup[curRankUpIdx+1].cost)
        local hasNum1 = tacticalVoApi:getPropNumByType(costTb[1].key)
        local hasNum2 = tacticalVoApi:getPropNumByType(costTb[2].key)
        local costItem1 = costTb[1]
        local costItem2 = costTb[2]
        local icon1 = G_addItem(bkg, self.layerNum, ccp(0,btnY+40), 40, costItem1, {anchorCcp=ccp(0,0.5), touchNum=2, isNoBg=true})
        local numLb1 = G_addLb(bkg, ccp(0,btnY+40), FormatNumber(hasNum1).."/"..FormatNumber(costItem1.num), 20, {anchorCcp=ccp(0,0.5)})
        local icon2 = G_addItem(bkg, self.layerNum, ccp(0,btnY+40), 40, costItem2, {anchorCcp=ccp(0,0.5), touchNum=2, isNoBg=true})
        local numLb2 = G_addLb(bkg, ccp(0,btnY+40), FormatNumber(hasNum2).."/"..FormatNumber(costItem2.num), 20, {anchorCcp=ccp(0,0.5)})

        local function qualityFun()
            if hasNum1<costItem1.num or hasNum2<costItem2.num then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aiTroops_lb22"),30)
                return
            end
            local needLv = componentUpCfg.rankup[curRankUpIdx+1].lv or 0
            if curLv<needLv then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("zjtz_lv_limit", {needLv}),30)
                return
            end
            local function requestCallBack(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tactical_upRank_success"),30)
                    -- self:refreshUI()

                    local curInfo = tacticalVoApi:getTacticalVoByPos(self.sIdx)
                    local curQuality = curInfo:getZjtzQuality()
                    local curStar = curInfo:getZjtzStar()
                    local parent = self.arrowSpTb[curStar]
                    if curStar==10 then
                        zjtzVoApi:playerEff(parent, 5, "zjtz_eff_arrow", true)

                        local lightParent = self.lightSpTb[self.sIdx][curQuality]
                        zjtzVoApi:playerEff(lightParent, 10, "zjtz_eff_light", true, function() self:refreshUI() end)

                        self.showUnlockEff = true
                    else
                        zjtzVoApi:playerEff(parent, 5, "zjtz_eff_arrow", true, function() self:refreshUI() end)
                    end
                end
            end
            socketHelper:component_extgradestar(self.sIdx, requestCallBack)
        end
        local qualityBtn = G_addSp(bkg, ccp(G_SW*0.5, btnY), "zjtz_btn2.png", {anchorCcp=ccp(0.5,0.5), childNum=2, layerNum=self.layerNum, touchNum=2, callFun=qualityFun})
        G_addLb(qualityBtn, G_getC(qualityBtn), getlocal("zjtz_btn_quality"), G_getLS(20, 18), {anchorCcp=ccp(0.5,0.5)})

        local sx = (G_SW-40-G_getW(numLb1)-40-G_getW(numLb2))*0.5
        icon1:setPositionX(sx)
        numLb1:setPositionX(sx + 40)
        icon2:setPositionX(sx + 40 + G_getW(numLb1))
        numLb2:setPositionX(sx + 40 + G_getW(numLb1) + 40)

        if hasNum1<costItem1.num then
            numLb1:setColor(G_ColorRed)
        end
        if hasNum2<costItem2.num then
            numLb2:setColor(G_ColorRed)
        end

        local nodeSp = CCNode:create()
        bkg:addChild(nodeSp)

        local sx = G_SW-135
        local sy = 300
        if G_getLS(2,1)==1 then
            G_addWrapLb(nodeSp, ccp(sx, sy), getlocal("zjtz_dccrl"), G_getLS(20, 18), 260, {anchorCcp=ccp(0.5,0.5)})
        else
            G_addLb(nodeSp, ccp(sx, sy), getlocal("zjtz_dccrl"), G_getLS(20, 18), {anchorCcp=ccp(0.5,0.5)})
        end
        sy = sy - 36

        local proBkg = G_addSp(nodeSp, ccp(sx, sy), "zjtz_jd_bkg.png", {anchorCcp=ccp(0.5,0.5)})
        G_addSp(proBkg, ccp(10, G_getH(proBkg)*0.5), "zjtz_nl1.png", {anchorCcp=ccp(0,0.5)})
        G_addSp(proBkg, ccp(G_getW(proBkg)-10, G_getH(proBkg)*0.5), "zjtz_nl2.png", {anchorCcp=ccp(1,0.5)})
        for i=1,10 do
            self.arrowSpTb[i] = G_addSp(proBkg, ccp(28+(i-1)*12, G_getH(proBkg)*0.5), "zjtz_jd"..((i<=curStar and curStar~=10) and 1 or 2)..".png", {anchorCcp=ccp(0,0.5)})
        end
        sy = sy - 36

        local addX=35
        local curTb = tacticalVoApi:getLvSxByQuality(curRankUpIdx)
        local nextTb = tacticalVoApi:getLvSxByQuality(curRankUpIdx+1)
        for k,v in pairs(nextTb) do
            local nameStr = getlocal("property_"..k)
            local curValue = zjtzVoApi:getEffectValueStr(k, curTb[k] or 0)
            local nextValue = zjtzVoApi:getEffectValueStr(k, v)
            G_addLb(nodeSp, ccp(sx-88+addX, sy), nameStr, G_getLS(20,18), {anchorCcp=ccp(1,0.5)})
            G_addWrapLb(nodeSp, ccp(sx-50+addX, sy), curValue, 18, 60, {anchorCcp=ccp(0.5,0.5), lbType="center"})
            G_addSp(nodeSp, ccp(sx+addX, sy), "zjtz_arrow_right.png", {anchorCcp=ccp(0.5,0.5)})
            G_addWrapLb(nodeSp, ccp(sx+50+addX, sy), nextValue, 18, 60, {anchorCcp=ccp(0.5,0.5), lbType="center", fColor=G_ColorGreenNew})
            sy = sy - 36
        end
    end
end

function zjtzDialog:refreshUI()
    local recordPoint=self.tv:getRecordPoint()
    self.tv:reloadData()
    self.tv:recoverToRecordPoint(recordPoint)
end

function zjtzDialog:showChangePanel(clickIdx)
    local function closePanelFun()
        if self.changeMaskPanel then
            self.changeMaskPanel:removeFromParentAndCleanup(true)
            self.changeMaskPanel = nil
        end
    end
    closePanelFun()
    local curInfo = tacticalVoApi:getTacticalVoByPos(self.sIdx)
    local curLv = curInfo:getZjtzLv()
    local hxTb = curInfo:getZjtzTb()

    self.changeMaskPanel=G_addScale9Sp(self.bgLayer, ccp(0,0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0,0), opacity=0, childNum=99, callFun=closePanelFun, layerNum=self.layerNum+1} )
    local bkgSp = G_addSp(self.changeMaskPanel, ccp(80, clickIdx<5 and 350 or (clickIdx<9 and 280 or 200)), "zjtz_panel_bkg.png", {anchorCcp=ccp(0,0)})
    local zfqCfg = componentUpCfg.Amplifiertype[ hxTb[clickIdx] ]
    local zfqPic = tacticalVoApi:getZfqPic(hxTb[clickIdx])

    local itemBkg = G_addSp(bkgSp, ccp(20, G_getH(bkgSp)-50), "zjtz_xp_bkg1.png", {anchorCcp=ccp(0,0.5), scale=0.7})
    G_addSp(itemBkg, G_getC(itemBkg), zfqPic, {anchorCcp=ccp(0.5,0.5)})
    local nameLb = G_addWrapLb(bkgSp, ccp(100, G_getPy(itemBkg)), getlocal("tactical_zjtz_xp_name"..hxTb[clickIdx]), G_getLS(20,16), 150, {anchorCcp=ccp(0,0.5), childNum=2})

    local isDown = true
    local hasNum = 0
    local curDNum = 1
    for k,v in pairs(hxTb) do
        if v==hxTb[clickIdx] then
            hasNum = hasNum + 1
            if k==clickIdx then
                curDNum = hasNum
            end
        end
    end
    if componentUpCfg.Proportion[curDNum]<1 then
        G_addSp(bkgSp, ccp(100+G_getW(nameLb), G_getPy(nameLb)), "zjtz_arrow_down.png", {anchorCcp=ccp(0,0.5)})
    end

    local attNameStr = zfqCfg.attribute
    local sttNum = math.min(zfqCfg.initial+zfqCfg.increase*curLv, zfqCfg.maxnum) * componentUpCfg.Proportion[curDNum]
    local maxNum = 0
    if attNameStr=="first" or attNameStr=="troopsAdd" or attNameStr=="arp" or attNameStr=="armor" then --先手值和带兵量不是百分比
        maxNum=(zfqCfg.maxnum or 0)
    else
        maxNum=((zfqCfg.maxnum or 0)*100)
    end

    local sxStr = getlocal("property_"..attNameStr)..zjtzVoApi:getEffectValueStr(attNameStr, sttNum, nil, nil, 6)
    local dqLb = G_addLb(bkgSp, ccp(20,110), getlocal("zjtz_dq"), G_getLS(20,16), {anchorCcp=ccp(0,0.5), childNum=2,})
    G_addWrapLb(bkgSp, ccp(20+G_getW(dqLb),110),sxStr,G_getLS(20,16), 260, {anchorCcp=ccp(0,0.5), childNum=2,fColor=G_ColorGreenNew, lbType="left"})

    G_addLb(bkgSp, ccp(20,65), getlocal("zjtz_bsDesc1", {zfqCfg.increase*curLv*100}), G_getLS(20,16), {anchorCcp=ccp(0,0.5), childNum=2,})

    G_addLb(bkgSp, ccp(20,35), getlocal("zjtz_bsDesc2", {(1-componentUpCfg.Proportion[curDNum])*100}), G_getLS(20,16), {anchorCcp=ccp(0,0.5), childNum=2,})
    local function changeFun()
        closePanelFun()
        tacticalVoApi:showZjtzGh(self.layerNum+1, function() self:refreshUI() end, self.sIdx, clickIdx)
    end
    local changeBtn = G_addSp(bkgSp, ccp(G_getW(bkgSp)-15, 15), "zjtz_btn_refresh.png", {anchorCcp=ccp(1,0), childNum=2, layerNum=self.layerNum+1, touchNum=5, callFun=changeFun, scale=0.8})
    -- G_addLb(changeBtn, G_getC(changeBtn), getlocal("zjtz_ghzl"), G_getLS(20, 18), {anchorCcp=ccp(0.5,0.5)})
end

function zjtzDialog:tick()

end

function zjtzDialog:dispose()
    G_rp("public/tactical/zjtz_main") 
    G_rp("public/tactical/zjtz_eff")
    G_rp("public/tactical/zjtz_eff2")
end