-- 飞艇皮肤
warAirShipSkinDialog=commonDialog:new()

function warAirShipSkinDialog:new(callFun)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    nc.callFun=callFun
    nc.proListArr = {}  --道具列表
    nc.cellTickTb = {}

    G_ap("boatImage/newUI2/newUI_build")
    G_ap("public/buildSkinUI")
    G_ap("public/warAirShip/warAirShip_troops", 1) -- 飞艇底框
    G_ap("public/warAirShip/warAirShip_streng", 1)

    G_ap("public/buildSkinUI") -- 属性

    return nc
end

function warAirShipSkinDialog:dispose()
    G_rp("boatImage/newUI2/newUI_build")
    G_rp("public/buildSkinUI")
    G_rp("public/warAirShip/warAirShip_troops", 1)
    G_rp("public/warAirShip/warAirShip_streng", 1)
    G_ap("public/buildSkinUI") -- 属性
    G_rj("public/airshipSkin/asSkinMainBg.jpg")

    self.selectSkinId = nil--玩家手动选择的皮肤
    self.selectedDayIndex = nil--配置中天数对应的index
    self.selectedPropId = nil--当配置中有多个道具对应相同时间时所选择的道具
    self.useItem = nil --使用按钮

    self.layerNum = nil

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

function warAirShipSkinDialog:initTableView()
    self.panelLineBg:setVisible(false)
    self.btnY = 367
    -- 背景
    G_addSp_noPlist(self.bgLayer,"public/airshipSkin/asSkinMainBg.jpg",ccp(G_SW/2, G_SH-80),{anchorCcp=ccp(0.5, 1), childNum=0})

    self.skinList = warAirShipVoApi:getSkinCfg()
    self.airTb=warAirShipTroopsVoApi:getAllFightAirShip()
    self.itemNum = 5 
    self.selectAirShip = self.airTb[1].sInfo.sid -- 默认选中的飞艇Id
    self.selectSkinId = 1 -- 默认选中的飞艇Id
    self:updateShowSkin(self.selectSkinId)

    self:refreshTopInfo()

    -- 属性总览
    local function showAttSD()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        require "luascript/script/game/scene/gamedialog/championshipWar/chamWarAttDialog"
        local buffDescList = warAirShipVoApi:getTotalBuffDescStr()
        warAirShipVoApi:showSkinAttSD(self.layerNum+1, buffDescList)
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW-50, G_SH-120), "", "build_skin_ui_icon.png", "build_skin_ui_icon.png", showAttSD, {anchorCcp=ccp(0.5,0.5), touchNum=3})

    -- 皮肤列表
    local skinTvBg = G_addSp(self.bgLayer, ccp(G_SW/2, 135), "asSkin_skinBg.png", {anchorCcp=ccp(0.5, 0), childNum=1, noTouch=true})
    local tvY1 = 140
    local tvH1 = 170
    local function callBack(...)
        return self:eventHandler_skin(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv_skin = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_SW, tvH1), nil)
    self.tv_skin:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 5)
    self.tv_skin:setAnchorPoint(ccp(0, 0))
    self.tv_skin:setPosition(ccp(0, tvY1))
    self.tv_skin:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv_skin, 2)

    -- 飞艇列表
    local botBg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, 130), "new_build_bkg1.png", CCRect(110, 91, 1, 1), CCSizeMake(G_SW, 182), {anchorCcp=ccp(0.5, 1), childNum=0})
    local midx=25
    local tvY=50
    local leftArrowSp=G_addSp(self.bgLayer, ccp(midx, tvY), "newUI_arrow_left.png", {anchorCcp=ccp(0.5,0.5),childNum=3} )
    local rifhtArrowSp=G_addSp(self.bgLayer, ccp(G_SW-midx, tvY), "newUI_arrow_right.png", {anchorCcp=ccp(0.5,0.5),childNum=3} )

    self.tvH_ship=110
    self.airShipCellW=125
    self.airShipW=#self.airTb*self.airShipCellW
    local function tvCallBack(...)
        return self:airShip_eventHandler(...)
    end

    local hd=LuaEventHandler:createHandler(tvCallBack)
    self.airShipTv=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(G_SW-100, self.tvH_ship),nil)
    self.airShipTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.airShipTv:setPosition(ccp(50, 0))
    self.bgLayer:addChild(self.airShipTv,2)
    self.airShipTv:setMaxDisToBottomOrTop(80)
    
    self:updateBySelected()
end

function warAirShipSkinDialog:updateAtt()
    local attShow = self.attBg and self.attBg:isVisible() or false
    if self.attBg then
        self.attBg:removeFromParentAndCleanup(true)
        self.attBg = nil
    end

    local attY = G_SH-165
    self.attBg=LuaCCScale9Sprite:createWithSpriteFrameName("build_skin_ui_sx_bkg2.png",CCRect(40,40,2,2),function()end)
    self.attBg:setAnchorPoint(ccp(0, 1))
    self.attBg:setContentSize(CCSizeMake(G_SW, 360))
    self.attBg:setPosition(0,attY)
    self.bgLayer:addChild(self.attBg,5)
    self.attBg:setVisible(attShow)

    local attBg2 = G_addScale9Sp(self.attBg, ccp(0, G_getH(self.attBg)), "build_skin_ui_sx_bkg2.png", CCRect(40,40,2,2), CCSizeMake(G_getW(self.attBg), 0), {anchorCcp=ccp(0,1), childNum=1})
    self.attBg:setOpacity(0)

    local function showSXInfo()
        if self.attBg:isVisible()==true then
            self.attBg:setVisible(false)
            self.sxBtn:setScaleY(-1)
        else
            self.attBg:setVisible(true)
            self.sxBtn:setScaleY(1)
        end

        self.sxBtn:setPosition(30, attY)
    end
    if self.sxBtn==nil then
        self.attBg:setVisible(false)
        self.sxBtn =G_addSp(self.bgLayer, ccp(30, attY), "build_skin_ui_skin_btn.png", {anchorCcp=ccp(0.5,0.5), childNum=12, layerNum=self.layerNum, touchNum=21, callFun=showSXInfo})
        self.sxBtn:setScaleY(-1)
    end

    local useAtt
    local ownAtt,ownShipType,ownAtt2
    local viewFlag = false
    if self.selectSkinId then
        local useSkinId = warAirShipVoApi:getSkinIdByAid(self.selectAirShip)
        useAtt = warAirShipVoApi:getUseAtt(self.selectSkinId)
        ownAtt,ownAtt2 = warAirShipVoApi:getOwnAtt(self.selectSkinId)

        -- if self.selectSkinId == useSkinId then
        -- else
        --     viewFlag = true
        -- end
    end
    
    local sx = 60
    local lx = 100
    local sy = G_getH(self.attBg)
    local bgW = G_getW(self.attBg) - lx
    local valueSpace = 100--加成属性值所在空间
    local fontSize = G_getLS(20,18)
    local showLineNum = G_getLS(2, 1)

    if viewFlag == true then
        local lb = G_addLb(self.attBg, ccp(sx, sy-20), getlocal("baseSkin_attView"), fontSize, {anchorCcp=ccp(0,0.5), fColor=ccc3(249,169,98)})
        G_addSp(self.attBg,ccp(sx-5, sy-20),"build_skin_ui_point.png",{anchorCcp = ccp(1,0.5)})
        sy = sy - 30
    end
    
    local nameUseLb = G_addLb(self.attBg, ccp(0,0), getlocal("baseSkin_att_use")..":", fontSize+2, {anchorCcp=ccp(0,0.5), fColor=ccc3(183,241,255)})
    nameUseLb:setPosition(ccp(sx,sy-20))
    sy = sy - 32
    --使用属性
    if useAtt then
        local showUseAtt = {}
        for k,v in pairs(useAtt) do
            table.insert(showUseAtt,{k,v,1})
        end
        local len = math.ceil(SizeOfTable(showUseAtt)/showLineNum)
        for idx=(len-1),0,-1 do
            local showIndex
            local lineH = 0
            local perTb
            for i=1,showLineNum do
                showIndex = idx * showLineNum + i
                if showIndex <= SizeOfTable(showUseAtt) then
                    local buffKey,buffValue = showUseAtt[showIndex][1],showUseAtt[showIndex][2]
                    local buffStrTb = G_getBuffDesc(buffKey,buffValue)
                    if buffStrTb then
                        local useAttValueLb=GetTTFLabel("+"..buffStrTb[2],fontSize)
                        local useAttLb=GetTTFLabel(buffStrTb[1],fontSize)
                        -- if i == 1 and showIndex == SizeOfTable(showUseAtt) then
                        --     if useAttLb:getContentSize().width + useAttValueLb:getContentSize().width > bgW then
                        --         useAttLb = GetTTFLabelWrap(buffStrTb[1],fontSize,CCSizeMake(bgW-useAttValueLb:getContentSize().width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                        --     end
                        -- else
                        --     if useAttLb:getContentSize().width + useAttValueLb:getContentSize().width > bgW/2 then
                        --         useAttLb = GetTTFLabelWrap(buffStrTb[1],fontSize,CCSizeMake(bgW/2-useAttValueLb:getContentSize().width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                        --     end
                        -- end
                        useAttLb:setAnchorPoint(ccp(0,1))
                        if i == 1 then
                            lineH = useAttLb:getContentSize().height + 2
                            useAttLb:setPosition(ccp(lx, sy))
                            perTb = {useAttLb,useAttValueLb}
                        else
                            if lineH < useAttLb:getContentSize().height + 2 then
                                lineH = useAttLb:getContentSize().height + 2
                                perTb[1]:setPositionY(sy)
                                perTb[2]:setPositionY(sy)
                            end
                            useAttLb:setPosition(ccp(lx+bgW/2, sy))
                        end
                        self.attBg:addChild(useAttLb,3)
                        useAttLb:setColor(G_textColor2)

                        useAttValueLb:setAnchorPoint(ccp(0,1))
                        useAttValueLb:setPosition(useAttLb:getPositionX()+useAttLb:getContentSize().width,useAttLb:getPositionY())
                        self.attBg:addChild(useAttValueLb,3)
                        useAttValueLb:setColor(G_ownedColor)                        
                    end
                end
            end
            sy = sy - lineH
        end
    else
        G_addLb(self.attBg, ccp(lx,sy-20), getlocal("baseSkin_noAtt"), fontSize, {anchorCcp=ccp(0,0.5), fColor=G_textColor2})
        sy = sy - 30
    end


    --拥有属性
    G_addLb(self.attBg, ccp(sx, sy-20), getlocal("baseSkin_att_own")..":", fontSize+2, {anchorCcp=ccp(0,0.5), fColor=ccc3(183,241,255)})
    sy = sy - 35
    if ownAtt or ownAtt2 then
        local showOwnAtt = {}
        if ownAtt then
            for k,v in pairs(ownAtt) do
                table.insert(showOwnAtt,{k,v,1})--1 对科技加成的拥有属性
            end
        end
        if ownAtt2 then
            for k,v in pairs(ownAtt2) do
                table.insert(showOwnAtt,{k,v,0})
            end
        end

        local len = math.ceil(SizeOfTable(showOwnAtt)/showLineNum)
        for idx=(len-1),0,-1 do
            local showIndex
            local lineH = 0
            local perTb
            for i=1,showLineNum do
                showIndex = idx * showLineNum + i
                if showIndex <= SizeOfTable(showOwnAtt) then
                    local buffKey,buffValue,bType = showOwnAtt[showIndex][1],showOwnAtt[showIndex][2],showOwnAtt[showIndex][3]

                    local buffStrTb = G_getBuffDesc(buffKey,buffValue, nil, {isSkillValueBuff=bType})
                    if buffStrTb and SizeOfTable(buffStrTb) > 0 then
                        local valueStr = "*"..buffStrTb[2]
                        if buffKey == "talentSkill" or buffKey == "skill" then
                            valueStr = "+"..buffStrTb[2]
                        end
                        local ownAttValueLb=GetTTFLabel(valueStr,fontSize)
                        local buffDescTitleStr = buffStrTb[1]
                        local ownAttLb=GetTTFLabel(buffDescTitleStr,fontSize)
                        -- if i == 1 and showIndex == SizeOfTable(showOwnAtt) then
                        --     if ownAttValueLb:getContentSize().width + ownAttLb:getContentSize().width > bgW then
                        --         ownAttLb = GetTTFLabelWrap(buffDescTitleStr,fontSize,CCSizeMake(bgW-ownAttValueLb:getContentSize().width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                        --     end
                        -- else
                        --     if ownAttValueLb:getContentSize().width + ownAttLb:getContentSize().width > bgW/2 then
                        --         ownAttLb = GetTTFLabelWrap(buffDescTitleStr,fontSize,CCSizeMake(bgW/2-ownAttValueLb:getContentSize().width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                        --     end
                        -- end
                        ownAttLb:setAnchorPoint(ccp(0,1))
                        if i == 1 then
                            lineH = ownAttLb:getContentSize().height + 2
                            ownAttLb:setPosition(ccp(lx, sy))
                            perTb = {ownAttLb,ownAttValueLb}
                        else
                            if lineH < ownAttLb:getContentSize().height + 2 then
                                lineH = ownAttLb:getContentSize().height + 2
                                perTb[1]:setPositionY(sy)
                                perTb[2]:setPositionY(sy)
                            end
                            ownAttLb:setPosition(ccp(lx + bgW/2, sy))
                        end
                        self.attBg:addChild(ownAttLb,3)
                        ownAttLb:setColor(G_textColor2)

                        ownAttValueLb:setAnchorPoint(ccp(0,1))
                        ownAttValueLb:setPosition(ownAttLb:getPositionX()+ownAttLb:getContentSize().width,ownAttLb:getPositionY())
                        self.attBg:addChild(ownAttValueLb,3)
                        ownAttValueLb:setColor(G_ownedColor)
                    end
                end
            end
            sy = sy - lineH
        end
    else
        G_addLb(self.attBg, ccp(lx,sy-20), getlocal("baseSkin_noAtt"), fontSize, {anchorCcp=ccp(0,0.5), fColor=G_textColor2})
        sy = sy - 30
    end

    local bh = 20
    attBg2:setContentSize(CCSizeMake(G_SW,G_getH(self.attBg)-sy+20))
    -- self.attBg:setPosition(0,attY - sy + 20)

    -- if self.attBg:isVisible()==false then
    --     self.sxBtn:setPosition(30, attY)
    -- else
    --     self.sxBtn:setPosition(ccp(30, G_getPy(self.attBg)-G_getH(self.attBg)))
    -- end
end

function warAirShipSkinDialog:refreshTopInfo()
    if self.topNode and G_isNull(self.topNode) == false then
        self.topNode:removeFromParentAndCleanup(true)
        self.topNode = nil
    end
    local nodeW, nodeH = G_SW, G_SH
    self.topNode = CCNode:create()
    self.topNode:setAnchorPoint(ccp(0, 0))
    self.topNode:setPosition(ccp(0, 0))
    self.topNode:setContentSize(CCSizeMake(nodeW, nodeH))
    self.bgLayer:addChild(self.topNode, 4)
    
    -- 属性展示框
    self:updateAtt() -- 刷新属性

    local iconStr, nameStr, strenth = warAirShipVoApi:getSkinIconAndName(self.selectSkinId)
    local cd = warAirShipVoApi:getSkinDataById(self.selectSkinId)
    -- 皮肤名字、拥有状态、强度
    self.nameLb_top = G_addLb(self.topNode, ccp(nodeW*0.5, nodeH-115), nameStr, G_getLS(20, 16), {anchorCcp=ccp(0.5,0.5), fColor=G_subTitleColor})
    local dressStr = getlocal("ac_zjdz_lab5", {getlocal("inownStr")})
    local lbColor = G_ColorRed
    local isUsed = false
    if cd and (cd == 0 or (cd > 0 and base.serverTime < cd)) then
        lbColor = G_ColorWhite
        dressStr = getlocal("ac_zjdz_lab5", {getlocal("asSkin_lb_noDress")})

        local aid = warAirShipVoApi:getSkinDressInfo(self.selectSkinId)
        if aid then
            isUsed = true
            dressStr = getlocal("ac_zjdz_lab5", {warAirShipVoApi:getAirShipName(aid)})
        end
    end
    self.dressLb_top = G_addLb(self.topNode, ccp(G_getPx(self.nameLb_top) + G_getW(self.nameLb_top)/2 + 5, G_getPy(self.nameLb_top)), dressStr, G_getLS(20, 16), {anchorCcp=ccp(0, 0.5), fColor=lbColor})
    G_addLb(self.topNode, ccp(G_getPx(self.nameLb_top), G_getPy(self.nameLb_top) - G_getH(self.nameLb_top)/2 - 5), getlocal("warAirShip_streng_qd", {strenth}), G_getLS(20, 16), {anchorCcp=ccp(0.5, 1)})

    self:updateBySelected()

    local proListData = warAirShipVoApi:getPropList(self.selectSkinId) -- 道具
    local isUnlock = true
    if cd == nil or (cd > 0 and (base.serverTime > cd)) then--未获得
        isUnlock = false
    end

    -- 使用按钮
    local curUsingSkin = warAirShipVoApi:getSkinIdByAid(self.selectAirShip) -- 选中飞艇当前用的皮肤
    local function clickUse()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        -- 飞艇派出不能更换皮肤
        local isOut=warAirShipTroopsVoApi:isOut(self.selectAirShip)
        if isOut then
            G_showTipsDialog(getlocal("asSkin_tips_out"))
            do return end
        end

        -- 飞艇皮肤没解锁
        local temp = warAirShipVoApi:getSkinDataById(self.selectSkinId)
        if temp == nil or (temp > 0 and (base.serverTime > temp)) then --未获得
            G_showTipsDialog(getlocal("asSkin_tips_noSkin"))
            do return end
        end
        
        -- 切换飞艇皮肤
        local tipStr
        local oType = 0 -- 1 卸下
        local isChangeAirShip = false
        local tempUsingSkin = warAirShipVoApi:getSkinIdByAid(self.selectAirShip)
        local otherAid = warAirShipVoApi:getSkinDressInfo(self.selectSkinId)

        if tempUsingSkin ~= nil then -- 当前使用了皮肤
            if G_checkIsSameNumber(tempUsingSkin, self.selectSkinId) then -- 当前使用的
                oType = 1
            end
        else
            if otherAid then -- 飞艇皮肤被别的飞艇用了
                isChangeAirShip = true
                local isOut2=warAirShipTroopsVoApi:isOut(otherAid)
                if isOut2 then
                    tipStr = getlocal("asSkin_tips_out2")
                end
            end
        end
        if tipStr then
            G_showTipsDialog(tipStr)
        else
            local function changeSkinSuccess()
                local tipsStr = oType == 1 and getlocal("asSkin_tips_unload") or getlocal("asSkin_tips_wearSuccess")
                G_showTipsDialog(tipsStr)

                self.selectedDayIndex = nil
                self.selectedPropId = nil
                self:updateBySelected()
                self:refreshTopInfo()
        
                if self.tv_skin then
                    local recordPoint=self.tv_skin:getRecordPoint()
                    self.tv_skin:reloadData()
                    self.tv_skin:recoverToRecordPoint(recordPoint)
                end


                if self.airShipTv then
                    local recordPoint=self.airShipTv:getRecordPoint()
                    self.airShipTv:reloadData()
                    self.airShipTv:recoverToRecordPoint(recordPoint)
                end
            end

            local function realChange()
                warAirShipVoApi:changeSkin(self.selectAirShip, self.selectSkinId, oType, changeSkinSuccess)
            end
            if isChangeAirShip == true then
                smallDialog:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), realChange, getlocal("dialog_title_prompt"), getlocal("asSkin_tips_skinUsing",{warAirShipVoApi:getAirShipName(otherAid), warAirShipVoApi:getAirShipName(self.selectAirShip)}), nil, self.layerNum + 1)
            else
                realChange()
            end
        end
    end
    local btnStr = getlocal("baseSkin_title")
    local btnPic = "asSkin_btnWear.png"
    local aID = warAirShipVoApi:getSkinDressInfo(self.selectSkinId)
    if G_checkIsSameNumber(curUsingSkin, self.selectSkinId) and self.selectAirShip == aID then 
        btnStr = getlocal("accessory_unware")
        btnPic = "asSkin_btnUnload.png"
    end
    local btnWear, menuWear, btnLb = G_addBtn(self.topNode, self.layerNum, ccp(G_SW-100, self.btnY+200), "", btnPic, btnPic,clickUse, {anchorCcp=ccp(0.5,0.5), childNum=2, touchNum=5})
    self.btnWear = btnWear
    self.menuWear = menuWear
    self.btnLb = btnLb

    self:refreshBtnUse()
end

-- 刷新皮肤装扮按钮
function warAirShipSkinDialog:refreshBtnUse()
    local isUnlock = true
    local cd = warAirShipVoApi:getSkinDataById(self.selectSkinId)
    if cd == nil or (cd > 0 and (base.serverTime > cd)) then--未获得
        isUnlock = false
    end

    local btnStr = getlocal("baseSkin_title")
    local aID = warAirShipVoApi:getSkinDressInfo(self.selectSkinId)

    if G_checkIsSameNumber(curUsingSkin, self.selectSkinId) and self.selectAirShip == aID then 
        btnStr = getlocal("accessory_unware")
    end
    -- if self.btnLb and self.btnLb.setString then
    --     self.btnLb:setString(btnStr)
    -- end
    self.btnWear:setVisible(isUnlock == true)
end

function warAirShipSkinDialog:updateShowSkin(skinId)
    if self.skinNode and G_isNull(self.skinNode) == false then
        self.skinNode:removeFromParentAndCleanup(true)
        self.skinNode = nil
    end
    local nodeW, nodeH = G_SW, G_SH
    self.skinNode = CCNode:create()
    self.skinNode:setAnchorPoint(ccp(0, 0))
    self.skinNode:setPosition(ccp(0, 0))
    self.skinNode:setContentSize(CCSizeMake(nodeW, nodeH))
    self.bgLayer:addChild(self.skinNode, 3)

    local shipX, shipY = G_SW*0.5, G_is5x(G_SH-510, G_SH-410)
    if tonumber(skinId) == 3 then
        shipX, shipY = G_SW*0.5, G_is5x(G_SH-510, G_SH-410) + 70
    end

    local shipSp=G_showAirShip(self.selectAirShip, nil, nil, nil, nil, nil, nil, {skinId=skinId, useParam=true})
    shipSp:setScale(0.8)
    if skinId then
        shipSp:setScale(1)
    end
    shipSp:setAnchorPoint(ccp(0.5,0.5))
    shipSp:setPosition(ccp(shipX+629, shipY+370))
    self.skinNode:addChild(shipSp, 2)

    local moveTo=CCMoveTo:create(2, ccp(shipX, shipY))
    local delay= CCDelayTime:create(0.67)
    local EaseExponential = CCEaseExponentialOut:create(moveTo)
    local acArr=CCArray:create()
    acArr:addObject(delay)
    acArr:addObject(EaseExponential)
    local seq=CCSequence:create(acArr)
    shipSp:runAction(seq)

    local up=CCMoveBy:create(3,CCPointMake(0,12))
    local down=CCMoveBy:create(3,CCPointMake(0,-12))
    local delay= CCDelayTime:create(2)
    local acArr=CCArray:create()
    acArr:addObject(delay)
    acArr:addObject(up)
    acArr:addObject(down)
    local seq=CCSequence:create(acArr)
    shipSp:runAction(CCRepeatForever:create(seq))
end

function warAirShipSkinDialog:createPropListLayer()
    local proListData = warAirShipVoApi:getPropList(self.selectSkinId)
    self.proListArr = {}
    self.selectedDayIndex = 1
    self.selectedPropId = proListData[1].propId

    if self.proListLayer then
        self.proListLayer:removeFromParentAndCleanup(true)
        self.proListLayer = nil
    end
    local statusCd = warAirShipVoApi:getSkinDataById(self.selectSkinId)
    local proListLayer = CCLayer:create()
    proListLayer:setAnchorPoint(ccp(0,0))
    proListLayer:setContentSize(CCSizeMake(G_SW,120))
    proListLayer:setPosition(0,0)
    self.proListLayer = proListLayer
    self.bgLayer:addChild(proListLayer,2)

    --获取途径 todo
    local function gotoGetFun(gType,gIndex)
        -- if gType == "baseSkin" and gIndex then
        --     if type(gIndex) == "number" then
        --         if gIndex == 1 then
        --             if base.mergedShopSwitch == 1 then
        --                 local td = allShopVoApi:showAllPropDialog(self.layerNum+1,"gems",4)
        --             else
        --                 local td=shopVoApi:showPropDialog(self.layerNum+1,true,4)
        --             end
        --         end
        --     else
        --         if gIndex == "pfzm" then--对应的产出活动名字，后续做活动时添加
        --             local pfzmVo = activityVoApi:getActivityVo(gIndex)
        --             if pfzmVo ~= nil and activityVoApi:isStart(pfzmVo) == true then
        --                 --todo 跳转活动
        --                 G_closeAllCommonDialog()
        --                 mainUI:showAcAndNote()
        --             end
        --         end
        --     end
        -- end
    end

    --未拥有 获取按钮
    local function addCallBack(tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local data = proListData[tag]
        self.selectedPropId = data.propId
        self.selectedDayIndex = tag
       
        local getList = {} -- 获取途径 todo
        local propNum= bagVoApi:getItemNumId(tonumber(RemoveFirstChar(data.propId))) or 0
        local item=FormatItem(data.pro,false)
        smallDialog:showItemGetTypeDialog(item[1],propNum,getList,self.layerNum+1,gotoGetFun)
        self:updateProListArr()
    end

    --已拥有  显示弹板详情
    local function selectFunc(tag)
        local data = proListData[tag]
        local propNum = bagVoApi:getItemNumId(tonumber(RemoveFirstChar(data.propId))) or 0

        -- 使用道具提示
        self.selectedPropId = data.propId
        self.selectedDayIndex = tag
        self:updateProListArr()
        return true
    end

    local width = 70
    local offsetX = 50
    for i= 1,#proListData do

        local data = proListData[i]
        local rd = FormatItem(data.pro)
        local proIcon, scale, iconBg = G_getItemIcon(rd[1],width,true,self.layerNum,selectFunc,nil,nil,nil,i)
        if proIcon then
            local skinIconBg = G_addSp(self.proListLayer, ccp((i-1) * (width + 20) + offsetX, self.btnY), "asSkin_propBg.png", {anchorCcp=ccp(0.5,0.5), childNum=1})
            skinIconBg:setOpacity(0)

            proIcon:setTouchPriority(-(self.layerNum-1)*20-20)
            proIcon:setAnchorPoint(ccp(0.5,0.5))
            proIcon:setPosition(G_getPx(skinIconBg), G_getPy(skinIconBg))
            self.proListLayer:addChild(proIcon, 2)

            local pNum=bagVoApi:getItemNumId(tonumber(RemoveFirstChar(data.propId))) or 0
            local proNumLb = G_addLb(proIcon, ccp(G_getW(proIcon) - 5, 5),"x" .. pNum,20, {anchorCcp=ccp(1,0), childNum=4, scale=1/(width/100)})
            if data.state == -1 then
                local mask = G_addScale9Sp(proIcon, getCenterPoint(proIcon), "BlackBg.png", CCRect(2,2,2,2), CCSizeMake(100, 100), {opacity = 100,anchorCcp=ccp(0.5,0.5), childNum=1})
                local addBtn,addMenu=G_addBtn(proIcon, self.layerNum, getCenterPoint(proIcon), nil, "build_skin_ui_plus.png", "build_skin_ui_plus.png",addCallBack, {touchNum = 21,tag = i, opacity = 60,anchorCcp=ccp(0.5,0.5),childNum=1, scale=1.2})
                -- addBtn:setOpacity(100)
            end
            local select=G_addSp(proIcon, getCenterPoint(proIcon), "build_skin_ui_cell_select.png", {anchorCcp=ccp(0.5,0.5), childNum=3, scale=1.1})
            select:setVisible(false)
            if pNum <= 0 then
                proNumLb:setColor(ccc3(255,0,0))
            else
                proNumLb:setColor(ccc3(255,255,255))
            end
            self.proListArr[i] = {select = select}

            if statusCd and data.day > 0 and self.selectedDayIndex == 1 then
                self.selectedDayIndex = i
                self.selectedPropId = data.propId
            end
        end
    end
    -- 使用道具按钮    
    local function useProp()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local pid = tonumber(RemoveFirstChar(self.selectedPropId))
        local propNum= bagVoApi:getItemNumId(pid) or 0
        if propNum <= 0 then
            G_showTipsDialog(getlocal("notenoughprop"))
        else -- 使用道具
            local function realUseFunc()
                local cd = warAirShipVoApi:getSkinDataById(self.selectSkinId)

                --前往使用道具
                local function useSuccess()
                    if G_checkCanRrefreshAfterRequest(self) == true then
                        if cd == 0 then
                        else
                            G_showTipsDialog(getlocal("asSkin_tips_usePropSuccess"))
                        end

                        self:refreshTopInfo()
                        self:updateBySelected() -- 刷新道具信息

                        if self.tv_skin then
                            local recordPoint=self.tv_skin:getRecordPoint()
                            self.tv_skin:reloadData()
                            self.tv_skin:recoverToRecordPoint(recordPoint)
                        end
                    end
                end
                warAirShipVoApi:changeSkinByUseProp(self.selectSkinId,self.selectedPropId,useSuccess,self.layerNum+1)
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),realUseFunc,getlocal("dialog_title_prompt"),getlocal("aclmzj_game_use_item"),nil,self.layerNum+1)
        end
    end
    local btnUse = G_addBtn(self.proListLayer, self.layerNum, ccp(G_SW-150, self.btnY), getlocal("use"), "newUI_btn4.png", "newUI_btn4.png", useProp, {anchorCcp=ccp(0.5,0.5), touchNum=3})
    local pid = tonumber(RemoveFirstChar(self.selectedPropId))
    local propNum= bagVoApi:getItemNumId(pid) or 0
    if propNum <= 0 then
        btnUse:setEnabled(false)
    end
    self.btnUse_prop = btnUse
    self:updateProListArr()
end

function warAirShipSkinDialog:updateProListArr()
    for key, value in pairs(self.proListArr) do
        value.select:setVisible(key == self.selectedDayIndex)
    end
    if self.btnUse_prop then
        local pid = tonumber(RemoveFirstChar(self.selectedPropId))
        local propNum= bagVoApi:getItemNumId(pid) or 0
        self.btnUse_prop:setEnabled(propNum > 0)
    end
end

--updateCellBox是否刷新选中框
function warAirShipSkinDialog:updateBySelected()
    if G_checkCanRrefreshAfterRequest(self) == false then
        return
    end

    if self.proListLayer then
        self.proListLayer:removeFromParentAndCleanup(true)
        self.proListLayer = nil
    end

    if self.selectSkinId then
        local statusCd = warAirShipVoApi:getSkinDataById(self.selectSkinId)
        local skinCfg = warAirShipVoApi:getSkinCfg(self.selectSkinId)
        if skinCfg then
            self:createPropListLayer()
        end
    end
end

function warAirShipSkinDialog:eventHandler_skin(handler,fn,idx,cel)
    local cellHeight = 90
    if fn=="numberOfCellsInTableView" then
        return math.ceil(SizeOfTable(self.skinList)/self.itemNum)
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(G_SW, cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

		local midW1 = 5
        local iconW = 114
		local sx=G_getCenterSx(G_SW, iconW, self.itemNum, midW1)
        
        local function skinTouch(a, b, tag)
            self.selectSkinId = tag
            -- 刷新顶上的展示信息
            self:refreshTopInfo()
            -- 飞艇皮肤展示
            self:updateShowSkin(self.selectSkinId)
            if self.tv_skin then
                local recordPoint=self.tv_skin:getRecordPoint()
                self.tv_skin:reloadData()
                self.tv_skin:recoverToRecordPoint(recordPoint)
            end
        end

        for i = 1, self.itemNum, 1 do
            local showIdx = idx * self.itemNum + i
            local skinCfg=self.skinList[showIdx]
            if skinCfg then
                local tickFlag = false -- 是不是需要在tick里刷新cd
                local skinId = skinCfg.id

                -- 图标背景
                local iconBg = G_addSp(cell, ccp(sx + (i-1)*(midW1+iconW), cellHeight), "asSkin_skinIconBg.png", {anchorCcp=ccp(0.5, 1), layerNum=self.layerNum, touchNum=3, tag=skinId, callFun=skinTouch})

                local skinPicStr = warAirShipVoApi:getSkinIconAndName(skinId)
                -- 皮肤图标
                local skinSp = G_addSp(iconBg, getCenterPoint(iconBg), skinPicStr, {anchorCcp=ccp(0.5, 0.5), noTouch=true, childNum=1, scale=0.8})
                -- 选中框
                if self.selectSkinId == skinId then
                    G_addSp(iconBg, getCenterPoint(iconBg), "asSkin_usingFlag.png", {anchorCcp=ccp(0.5, 0.5), noTouch=true, childNum=1})
                end
                -- 哪个飞艇穿着呢
                local aID = warAirShipVoApi:getSkinDressInfo(skinId)
                if aID then -- 飞艇角标
                    local flagPicStr = "airship_prop_"..aID..".png"
                    G_addSp(iconBg, ccp(G_getW(iconBg), G_getH(iconBg)), flagPicStr, {anchorCcp=ccp(1, 1), scale=0.45, childNum=2})
                end
                -- 拥有时效
                local cdBg = G_addSp(iconBg, ccp(G_getW(iconBg)/2, 0), "asSkin_stateBg.png", {anchorCcp=ccp(0.5, 0), childNum=3})
                local cd = warAirShipVoApi:getSkinDataById(skinId)
                local lbStr = ""
                if cd == 0 then -- 永久拥有的
                    lbStr = getlocal("foreverTime")
                elseif cd and cd > base.serverTime then -- 限时的
                    tickFlag = true
                    lbStr = GetTimeStrForFleetSlot(cd - base.serverTime)
                else
                    lbStr = getlocal("inownStr")
                end
                local useCdLb = G_addWrapLb(cdBg, getCenterPoint(cdBg), lbStr, G_getLS(20,14), G_getW(cdBg)-5, {anchorCcp=ccp(0.5,0.5),lbType="center"})
                if tickFlag == true then
                    table.insert(self.cellTickTb,{useCdLb, skinId})
                end
            end

        end

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

function warAirShipSkinDialog:airShip_eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.airShipW, self.tvH_ship)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local function tabFun(a,b,tag)
            if self.airShipTv:getScrollEnable()==true and self.airShipTv:getIsScrolled()==false then
                print(a,b,tag)

                local sid=self.airTb[tag].sInfo.sid

                if sid == self.selectAirShip then

                else
                    self.selectAirShip = sid
                    local useSkinId = warAirShipVoApi:getSkinIdByAid(sid)
                    self:updateShowSkin(useSkinId)
                    -- self.selectSkinId = useSkinId

                    if self.airShipTv then
                        local recordPoint=self.airShipTv:getRecordPoint()
                        self.airShipTv:reloadData()
                        self.airShipTv:recoverToRecordPoint(recordPoint)
                    end

                    self:refreshTopInfo()
                end
            end
        end

        for k,v in pairs(self.airTb) do
            local sx=self.airShipCellW*(k-0.5)
            local sy=self.tvH_ship*0.5

            local bkgPic="warAirShip_listBtn2.png"
            if self.selectAirShip == v.sInfo.sid then
                bkgPic="warAirShip_listBtn1.png"
            end
            local bkgSp=G_addSp(cell, ccp(sx, sy), bkgPic, {anchorCcp=ccp(0.5,0.5), childNum=1})

            local aSp = G_showAirShip(v.sInfo.sid, nil, true, true, tabFun)
            local scale=math.min(self.airShipCellW/G_getW(aSp), self.tvH_ship/G_getH(aSp))
            aSp:setScale(scale)
            aSp:setAnchorPoint(ccp(0.5,0.5))
            aSp:setTag(k)
            aSp:setPosition(sx, sy)
            if warAirShipVoApi:getSkinIdByAid(v.sInfo.sid) and tonumber(warAirShipVoApi:getSkinIdByAid(v.sInfo.sid)) == 3 then
                aSp:setPosition(sx, sy + 15)
            end
            aSp:setTouchPriority(-(self.layerNum-1)*20-3)
            cell:addChild(aSp,3)

            local isOut=warAirShipTroopsVoApi:isOut(v.sInfo.sid)
            if isOut then
                G_addSp(cell, ccp(sx-G_getW(bkgSp)/2+30, sy+20), "warAirShip_troops_fight.png", {anchorCcp=ccp(0.5,0.5), childNum=10})
            end

            local curId=warAirShipTroopsVoApi:getTempAirShipId(self.troopsType)
            if v.sInfo.sid==curId then
                G_addSp(cell, ccp(sx+30, sy-20), "warAirShip_troops_gou.png", {anchorCcp=ccp(0.5,0.5), childNum=10})
            end
        end

        return cell
    end
end

function warAirShipSkinDialog:tick()
    if G_checkCanRrefreshAfterRequest(self) == true then
        --刷新玩家获得的皮肤CD
        if self and self.cellTickTb then
            for k,v in pairs(self.cellTickTb) do
                if v then
                    local useCdLb = tolua.cast(v[1],"CCLabelTTF")
                    if useCdLb then
                        local statusCd = warAirShipVoApi:getSkinDataById(v[2])
                        local lbStr = ""
                        if statusCd == 0 then -- 永久拥有的
                            lbStr = getlocal("foreverTime")
                        elseif statusCd and statusCd > base.serverTime then -- 限时的
                            lbStr = GetTimeStrForFleetSlot(statusCd - base.serverTime)
                        else
                            lbStr = getlocal("inownStr")
                        end
                        useCdLb:setString(lbStr)
                    end
                end
            end
        end
    end
end
