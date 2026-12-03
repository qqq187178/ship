
-- 战地孤岛 排行榜界面 
warLandRankDialog=commonDialog:new()

function warLandRankDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/acBbw/acBbwImages2021")
    G_ap("public/seaDrillWar/seaDrillWar")
    return nc
end

function warLandRankDialog:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
    G_rp("public/acBbw/acBbwImages2021")
    G_rp("public/seaDrillWar/seaDrillWar")
    G_rj("public/warLand/warLand_banner_2.png")
end

function warLandRankDialog:resetTab()
    for k,v in pairs(self.allTabs) do
        v:removeFromParentAndCleanup(true)
    end
    self.panelLineBg:setVisible(false)

    G_addSp_noPlist(self.bgLayer, "public/warLand/warLand_banner_2.png", ccp(0,G_SH-80), {noTouch=true,anchorCcp=ccp(0,1), childNum=0})

    local paramTb = {nil,nil,{warLandVoApi:getCfg("likeLimit")},{warLandVoApi:getCfg("dmgUp")*100},{warLandVoApi:getCfg("likeLimit")}}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-50, G_SH-120), 5, "warLand_rankInfo", {touchNum=6,anchorCcp=ccp(0.5,0.5), paramTb=paramTb, childNum=5})
end

function warLandRankDialog:initTableView()

    local headerBgSp = G_addScale9Sp(self.bgLayer, ccp(G_SW/2,G_SH-315), "newUI_bkg6.png",CCRect(9, 9, 2, 2), CCSizeMake(613, 30), {anchorCcp=ccp(0.5,0.5), childNum=1})

    self.posXTb = {55,325,500}
    self.lbWidthTb = {100,200,110}
    local wordTb = {getlocal("rank"),getlocal("heroTrial_help_title1"),getlocal("warLand_boom")}
    for k,v in pairs(wordTb) do
        G_addWrapLb(self.bgLayer, ccp(self.posXTb[k], G_getPy(headerBgSp)), v, G_getLS(20,16), self.lbWidthTb[k], {anchorCcp=ccp(0.5,0.5), childNum=3, lbType="center", lbTypeV="center"})
    end

    self.cellWidth = G_SW
    self.cellHeight = 115
    self.dataList = warLandVoApi:getRankList()
    self.tvNum = math.min(SizeOfTable(self.dataList), warLandVoApi:getCfg("showLimit"))
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth, G_getPy(headerBgSp)-20),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(0,0)
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(50)
end

function warLandRankDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.cellWidth, self.cellHeight)
    elseif fn=="tableCellAtIndex" then
    
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellRank = idx + 1
        local cellData = self.dataList[cellRank]
        local uid = cellData[1]
        local nameStr = cellData[2]
        local pic = cellData[4]
        local bpic = cellData[5]
        local apic = cellData[6]
        local score = cellData[3]

        local cellBg = G_addSp(cell, ccp(self.cellWidth/2, self.cellHeight/2), "ac_bbw_rank_bkg4.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
        local bgWidth,bgHeight = G_getW(cellBg), G_getH(cellBg)
        if idx < 3 then
            G_addSp(cellBg,ccp(0,bgHeight/2),"seaDrillWar_rank"..(cellRank)..".png",{anchorCcp=ccp(0,0.5), childNum=1})
        end
        local wordTb = {cellRank,nameStr,FormatNumber(score)}
        for k,v in pairs(wordTb) do
            if k == 1 then
                if v > 3 then
                    G_addSp(cellBg, ccp(self.posXTb[k]-12, bgHeight/2), "ac_bbw_rank_bkg_decoration_new.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
                    G_addWrapLb(cellBg, ccp(self.posXTb[k]-12, bgHeight/2+5), v, 20, self.lbWidthTb[k], {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
                end
            else
                G_addWrapLb(cellBg, ccp(self.posXTb[k]-12, bgHeight/2), v, G_getLS(20,16), self.lbWidthTb[k], {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
                if k == 2 then
                    local params = {}
                    params.posX = 125
                    params.headWidth = 80
                    params.posY = G_getH(cellBg)/2 + params.headWidth/2
                    params.parent = cellBg
                    params.pic = pic
                    params.border = bpic
                    params.add = apic
                    G_addPhotoCommon(params)
                end
            end
        end

        if G_checkIsSameNumber(uid, playerVoApi:getUid()) == false then
            local function btnHandler(tag)
                if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                    if not G_checkClickEnable() then
                        do return end
                    else
                        base.setWaitTime = G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    G_closeAllCommonDialog()
                    local landData = {uid=uid, name=nameStr}
                    warLandVoApi:showCityHandler(3, landData)
                end
            end

            -- 点赞
            local btnItem1 = G_addBtn(cellBg, self.layerNum, ccp(575, G_getH(cellBg)/2), nil, "warLand_btn_goto.png", "warLand_btn_goto.png", btnHandler, {useBtn6=true, touchNum=3, childNum=1, anchorCcp=ccp(0.5,0.5)})
        end

        return cell
   elseif fn=="ccTouchBegan" then
       return true
   elseif fn=="ccTouchMoved" then
   elseif fn=="ccTouchEnded"  then
   end
end
