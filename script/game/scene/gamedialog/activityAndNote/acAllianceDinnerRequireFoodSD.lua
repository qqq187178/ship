-- 军团宴会 请求、赠送菜品的入口
acAllianceDinnerRequireFoodSD=newSmallDialog:new()

function acAllianceDinnerRequireFoodSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function newSmallDialog:removePlistOrJpg()
    G_rj("public/acAllianceDinner/ac_ADinner_topBkg.png")
end

function acAllianceDinnerRequireFoodSD:initContent()
    local function reqCallBack()
        self:initMain()
    end
    acAllianceDinnerVoApi:refreshHelpList(reqCallBack)
end

function acAllianceDinnerRequireFoodSD:initMain()
    self.bgSize = CCSizeMake(self.dialogWidth, self.dialogHeight)
    self.fid = self.dataTb.fid
    self.callFunc = self.dataTb.callFunc
    local topBkg = G_addSp_noPlist(self.bgLayer, "public/acAllianceDinner/ac_ADinner_topBkg.png", ccp(self.bgSize.width*0.5,self.bgSize.height-50), {anchorCcp=ccp(0.5,1), childNum=1})

    -- 菜品图标
    local foodCfg = acAllianceDinnerVoApi:getDishCfg(self.fid)
    local dishBg =  G_addSp(topBkg, ccp(G_getW(topBkg)/2, G_getH(topBkg) - 100), "ac_ADinner_dishBg.png", {anchorCcp=ccp(0.5, 0.5), childNum=1})
    
    local dish = FormatItem(foodCfg.prop)[1]
    local iconSize = 100
    local itemIcon, iconScale = G_getItemIcon(dish,iconSize,true,self.layerNum,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,1)
    itemIcon:setAnchorPoint(ccp(0.5, 0.5))
    itemIcon:setPosition(ccp(dishBg:getPositionX(), dishBg:getPositionY()))
    itemIcon:setTouchPriority(-(self.layerNum-1)*20-3)
    topBkg:addChild(itemIcon, 2)
    
    -- 拥有数量
    local curOwnNum = acAllianceDinnerVoApi:getDoneFoodCount(self.fid)
    self.curOwnNumLb = G_addLb(topBkg, ccp(dishBg:getPositionX()+25, dishBg:getPositionY()-65), "x"..curOwnNum, G_getLS(20, 18), {anchorCcp=ccp(0, 0), childNum=3})
    
    -- 请求料理的部分
    self:initSelfRequire()

    -- 成员的请求记录
    self:initOtherRequire()

    -- 关闭按钮
    local function closeFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if self.callFunc then
            self.callFunc()
        end
        self:close()
    end
    local btnClose = G_addBtn(self.bgLayer, self.layerNum, ccp(self.bgSize.width/2, 20), getlocal("fight_close"), "newUI_btn5.png", "newUI_btn5.png", closeFunc, {anchorCcp=ccp(0.5, 0), childNum=2, touchNum=3})
end

function acAllianceDinnerRequireFoodSD:initSelfRequire()
    local acVo = acAllianceDinnerVoApi:getAcVo()
    local selfReqireBg = G_addScale9Sp(self.bgLayer, ccp(self.bgSize.width/2, self.bgSize.height-235), "newUI_bkg9.png", CCRect(14, 14, 1, 1), CCSizeMake(self.bgSize.width-10, 125), {anchorCcp=ccp(0.5, 1), childNum=2})
    self.selfReqireBg = selfReqireBg
    -- 标题
    local selfTitleBg = G_addSp(selfReqireBg, ccp(G_getW(selfReqireBg)/2, G_getH(selfReqireBg)), "newUI_titleBkg3.png", {anchorCcp=ccp(0.5, 1), childNum=1})
    local titleLb = G_addLb(selfTitleBg, getCenterPoint(selfTitleBg), getlocal("activity_ADinner_lb_titleRequire"), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=1})
    -- 剩余可求助的料理的个数
    local receiveNum = acVo.todayReceiveNum or 0
    local receiveLimit = acAllianceDinnerVoApi:getAcCfg("getLimit")
    self.leftReceiveLb = G_addLb(selfReqireBg, ccp(G_getW(selfReqireBg)/2, G_getH(selfReqireBg)-46), getlocal("activity_ADinner_lb_canReceiveNum", {receiveLimit-receiveNum, receiveLimit}), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=1, fColor=G_subTitleColor})
    -- 求助按钮
    local function requireFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        -- 没军团
        local selfAlliance=allianceVoApi:getSelfAlliance()
        if selfAlliance == nil then -- 没军团
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_war_sign_no_alliance"),28)
            do return end
        end

        -- 求助次数到上限了
        if receiveNum >= receiveLimit then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_ADinner_tips_receiveGetLimit"),28)
            do return end
        end

        -- 已经发出了求出信息
        local acVo = acAllianceDinnerVoApi:getAcVo()
        if acVo.requireFlag ~= "" then -- 有我自己的求助信息
            local fName = acAllianceDinnerVoApi:getFoodName(acVo.requireFlag)
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_ADinner_tips_hasRequired", {fName}),28)
            do return end
        end

        local function callBackFunc()
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_ADinner_tips_requireSuccess"),28)
            self:refreshUI()
        end
        acAllianceDinnerVoApi:requireFood(self.fid, callBackFunc)
    end
    self.btnRequire = G_addBtn(selfReqireBg, self.layerNum, ccp(G_getW(selfReqireBg)/2, 30), getlocal("rebelReactor_lb40"), "newUI_btn4.png", "newUI_btn4.png", requireFunc, {anchorCcp=ccp(0.5, 0.5), childNum=2, touchNum=3})
end

function acAllianceDinnerRequireFoodSD:initOtherRequire()
    local acVo = acAllianceDinnerVoApi:getAcVo()
    local bgY = self.selfReqireBg:getPositionY() - G_getH(self.selfReqireBg) - 8
    local bgH = bgY - 90
    local otherBg = G_addScale9Sp(self.bgLayer, ccp(self.bgSize.width/2, bgY), "newUI_bkg9.png", CCRect(14, 14, 1, 1), CCSizeMake(self.bgSize.width-10, bgH), {anchorCcp=ccp(0.5, 1), childNum=2})
    -- 标题
    local otherTitleBg = G_addSp(otherBg, ccp(G_getW(otherBg)/2, G_getH(otherBg)), "newUI_titleBkg3.png", {anchorCcp=ccp(0.5, 1), childNum=1})
    local titleLb = G_addLb(otherTitleBg, getCenterPoint(otherTitleBg), getlocal("activity_ADinner_lb_titleGive"), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=1})
    -- 剩余可以赠送料理的个数
    local givenNum = acVo.todayGiveNum or 0
    local giveLimit = acAllianceDinnerVoApi:getAcCfg("sendLimit")
    self.leftGiveLb = G_addLb(otherBg, ccp(G_getW(otherBg)/2, G_getH(otherBg)-46), getlocal("activity_ADinner_lb_canGiveNum", {giveLimit-givenNum, giveLimit}), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=1, fColor=G_subTitleColor})

    self.requireLog = acAllianceDinnerVoApi:getRequireLog(self.fid)
    
    local tvY = 5
    local tvH = self.leftGiveLb:getPositionY() - G_getH(self.leftGiveLb)/2 - 5 - 5

    self.noRecordLb = G_addLb(otherBg, ccp(G_getW(otherBg)/2, tvY + tvH/2), getlocal("platWar_noRecord"), G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5), childNum=2})

    self:initRequireLog(otherBg, tvY, tvH)
end

function acAllianceDinnerRequireFoodSD:initRequireLog(parent, tvY, tvH)
    if self.requireLog and self.noRecordLb then
        self.noRecordLb:setVisible(#self.requireLog <= 0 )
    end

    local tvW = self.bgSize.width - 10
    local cellH = 60
    local function tvCallBack(handler,fn,index,cel)
        if fn=="numberOfCellsInTableView" then
            -- local acVo = acAllianceDinnerVoApi:getAcVo()
            -- if acVo.requireFlag == true then -- 有我自己的求助信息
            --     return (SizeOfTable(self.requireLog) + 1)
            -- else
            --     return SizeOfTable(self.requireLog)
            -- end
            return 40
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(tvW,cellH)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            -- 请求记录展示
            self:initRequireCell(cell, tvW, cellH, index + 1)
            
            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded" then
        end
    end
    local tvSize=CCSizeMake(tvW, tvH)
    local hd=LuaEventHandler:createHandler(tvCallBack)
    local tv=LuaCCTableView:createWithEventHandler(hd,tvSize,nil)
    tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    tv:setMaxDisToBottomOrTop(100)
    tv:setPosition(0, tvY)
    parent:addChild(tv, 1)
    self.recordTv = tv
end

function acAllianceDinnerRequireFoodSD:initRequireCell(cell, tvW, cellH, dataIndex)
    local requireSingle = self.requireLog[dataIndex]
    if requireSingle == nil then
        do return end
    end
    local backsprite = G_addScale9Sp(cell, ccp(tvW/2, cellH), "newUI_bkg9.png", CCRect(14, 14, 1, 1), CCSizeMake(tvW - 10, cellH-5), {anchorCcp=ccp(0.5, 1), childNum=1})

    -- 玩家头像
    -- {名字, lv, 头像, uid, fid, vip等级}
    local requireData = self.requireLog[dataIndex].info
    local nameStr = requireData.nickname
    local lv = requireData.level
    local headId = requireData.pic
    local uid = requireData.uid
    local selfUid = playerVoApi:getUid()
    local apic = ""
    local bpic = ""
    local originIndex = self.requireLog[dataIndex].index -- 原始的自然下标
    local photoSp = playerVoApi:getPlayerPhotoSpGroup(headId,{apic,bpic},"Icon_BG.png",nil)
    photoSp:setScale(50/G_getW(photoSp))
    photoSp:setAnchorPoint(ccp(0, 0.5))
    photoSp:setPosition(ccp(5, G_getH(backsprite)/2))
    backsprite:addChild(photoSp, 2)

    local lbSize = G_getLS(20, 16)
    -- 名字
    local namePos = ccp(78, G_getH(backsprite)/2)
    local nameStr = G_getShowNameForGm(uid,nameStr)

    local nameLb = GetTTFLabelWrap(nameStr,lbSize,CCSizeMake(330,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
    nameLb:setPosition(namePos);
    nameLb:setAnchorPoint(ccp(0, 0))
    backsprite:addChild(nameLb,2);

    -- 等级
    local lvLb = GetTTFLabelWrap(G_LV()..lv,lbSize,CCSizeMake(330,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    lvLb:setPosition(namePos);
    lvLb:setAnchorPoint(ccp(0, 1))
    backsprite:addChild(lvLb,2);

    -- 赠送按钮
    local dishCfg = acAllianceDinnerVoApi:getDishCfg(self.fid)
    local foodInfo = FormatItem(dishCfg.prop)[1]
    local btnY = G_getH(backsprite)/2
    local btnW = 85
    local btnX = G_getW(backsprite)-5-btnW/2
    local btnStr = getlocal("rechargeGifts_giveLabel")
    local btnPic1, btnPic2 = "newUI_btn6.png", "newUI_btn6.png"
    if uid == selfUid then
        btnStr = getlocal("activity_ADinner_lb_btnCancel")
        btnPic1, btnPic2 = "newUI_btn4.png", "newUI_btn4.png"
    end
    local function giveFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        -- 自己的请求
        if selfUid == uid then
            local function callBackFunc()
                self:refreshUI()
            end
            acAllianceDinnerVoApi:cancelRequire(self.fid, callBackFunc)
            do return end
        end

        -- 送给别人
        -- 自己拥有的数量不够
        if acAllianceDinnerVoApi:getDoneFoodCount(self.fid) <= 0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_gpsj_lb8", {foodInfo.name}),28)
            do return end
        end
        local function onConfirm()
            self:giveFood(originIndex)
        end
        local tipStr = getlocal("activity_ADinner_tips_giveConfirm",{foodInfo.name, nameStr})
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),tipStr,nil,self.layerNum+1)
    end
    local giveBtn = G_addBtn(backsprite, self.layerNum, ccp(btnX, btnY), "", btnPic1, btnPic2, giveFunc, {anchorCcp=ccp(0.5, 0.5), childNum=2, touchNum=3})
    giveBtn:setScaleX(75/G_getW(giveBtn))
    giveBtn:setScaleY(35/G_getH(giveBtn))
    local giveLb = G_addLb(backsprite, ccp(btnX, btnY), btnStr, G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=3})

end

function acAllianceDinnerRequireFoodSD:giveFood(index)
    local acVo = acAllianceDinnerVoApi:getAcVo()
    -- 没军团
    local selfAlliance=allianceVoApi:getSelfAlliance()
    if selfAlliance == nil then -- 没军团
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_war_sign_no_alliance"),28)
        do return end
    end

    -- 赠送次数到上限了
    local givenNum = acVo.todayGiveNum or 0
    local giveLimit = acAllianceDinnerVoApi:getAcCfg("sendLimit")
    if givenNum >= giveLimit then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_ADinner_tips_giveGetLimit"),28)
        do return end
    end

    local function reqCallBack()
        self:refreshUI()
    end

    acAllianceDinnerVoApi:giveFood(index, reqCallBack, self.fid)
end

function acAllianceDinnerRequireFoodSD:refreshUI()
    if self:checkCanRefresh() == false then
        do return end
    end
    self.requireLog = acAllianceDinnerVoApi:getRequireLog(self.fid)

    if self.requireLog == nil then
        do return end
    end
    if self.noRecordLb and tolua.cast(self.noRecordLb, "CCLabelTTF") and self.requireLog then
        if #self.requireLog <= 0 then
            self.noRecordLb:setVisible(true)
        else
            self.noRecordLb:setVisible(false)
        end
    end

    if self.recordTv then
        local recordPoint=self.recordTv:getRecordPoint()
        self.recordTv:reloadData()
        self.recordTv:recoverToRecordPoint(recordPoint)
    end

    local acVo = acAllianceDinnerVoApi:getAcVo()
    if self.leftGiveLb and tolua.cast(self.leftGiveLb, "CCLabelTTF") then
        -- 剩余可以赠送料理的个数
        local givenNum = acVo.todayGiveNum or 0
        local giveLimit = acAllianceDinnerVoApi:getAcCfg("sendLimit")
        self.leftGiveLb:setString(getlocal("activity_ADinner_lb_canGiveNum", {giveLimit-givenNum, giveLimit}))
    end

    if self.leftReceiveLb and tolua.cast(self.leftReceiveLb, "CCLabelTTF") then
        local receiveNum = acVo.todayReceiveNum or 0
        local receiveLimit = acAllianceDinnerVoApi:getAcCfg("getLimit")
        self.leftReceiveLb:setString(getlocal("activity_ADinner_lb_canReceiveNum", {receiveLimit-receiveNum, receiveLimit}))
    end
end