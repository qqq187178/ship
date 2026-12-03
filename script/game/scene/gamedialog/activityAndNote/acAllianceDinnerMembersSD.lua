-- 军团宴会 可以碰杯的成员列表
acAllianceDinnerMembersSD=newSmallDialog:new()

function acAllianceDinnerMembersSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.memberData = {}

	return nc
end

function acAllianceDinnerMembersSD:initContent()
    self.bgSize = CCSizeMake(self.dialogWidth, self.dialogHeight)
    self.callFunc = self.dataTb.callFunc

    self.noDataLb = G_addLb(self.bgLayer, getCenterPoint(self.bgLayer), getlocal("activity_ADinner_lb_noOne"), G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5)})
    self.noDataLb:setVisible(false)

    -- 刷新数据
    local function reqCallFunc()
        self.memberData = acAllianceDinnerVoApi:getDinnerMembers()
        self:initMembersInfo()
    end
    acAllianceDinnerVoApi:getDinnerInfo(reqCallFunc)
end

function acAllianceDinnerMembersSD:initMembersInfo()
    if #self.memberData <= 0 then
        self.noDataLb:setVisible(true)
    end

    local tvW = self.bgSize.width
    local tvY = 70
    local cellH = 60
    local function tvCallBack(handler,fn,index,cel)
        if fn=="numberOfCellsInTableView" then
            return SizeOfTable(self.memberData)
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(tvW,cellH)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local memberIndex = index + 1
            local data = self.memberData[memberIndex]

            -- 背景
            local bgSprite = G_addScale9Sp(cell, ccp(tvW/2, cellH), "newUI_bkg9.png", CCRect(14, 14, 1, 1), CCSizeMake(tvW - 10, cellH-5), {anchorCcp=ccp(0.5, 1), childNum=1})

            self:addCellContent(bgSprite, data)

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded" then
        end
    end
    local tvSize=CCSizeMake(tvW, self.bgSize.height - 55 - tvY)
    local hd=LuaEventHandler:createHandler(tvCallBack)
    local tv=LuaCCTableView:createWithEventHandler(hd,tvSize,nil)
    tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    tv:setMaxDisToBottomOrTop(100)
    tv:setPosition(0, tvY)
    self.bgLayer:addChild(tv, 1)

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

        self:close()
    end
    local btnClose = G_addBtn(self.bgLayer, self.layerNum, ccp(self.bgSize.width/2, 45), getlocal("fight_close"), "newUI_btn5.png", "newUI_btn5.png", closeFunc, {anchorCcp=ccp(0.5, 0.5), childNum=1, touchNum=5})
end

function acAllianceDinnerMembersSD:addCellContent(backsprite, memberInfo)
    -- 玩家头像
    local uid = memberInfo.uid
    local nameStr = memberInfo.nickname
    local lv = memberInfo.level
    local headId = pic or 1
    local apic = ""
    local bpic = ""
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

    -- 自己当前正在碰杯的人
    local acVo = acAllianceDinnerVoApi:getAcVo()
    local cheerToOther
    if acVo and acVo.cheerTo then
        cheerToOther = acVo.cheerTo
    end

    -- 碰杯按钮
    local btnY = G_getH(backsprite)/2
    local btnW = 120
    local btnX = G_getW(backsprite)-5-btnW/2
    local function cheerFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        -- 碰杯cd时间没到
        local acVo = acAllianceDinnerVoApi:getAcVo()
        local cheerCd = acAllianceDinnerVoApi:getAcCfg("cheersCd")
        if acVo.lastCheerTime and acVo.lastCheerTime > 0 and (acVo.lastCheerTime + cheerCd > base.serverTime) then
            local cdLeft = acVo.lastCheerTime + cheerCd - base.serverTime
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_ADinner_tips_cheerCD", {cdLeft}),28)
            do return end
        end

        local cheerToOther
        if acVo and acVo.cheerTo then
            cheerToOther = acVo.cheerTo
        end

        if cheerToOther ~= nil and cheerToOther.et > base.serverTime then -- 当前自己有等待碰杯被接受的对象
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_ADinner_lb_cheeringTips"),28)
            do return end
        end
        
        -- 发送碰杯请求
        local function reqCallBack()
            if self.callFunc then
                self.callFunc()
            end
            self:close()
        end
        acAllianceDinnerVoApi:sendCheerReq(uid, reqCallBack)
    end
    local btnStr = getlocal("activity_ADinner_lb_btnCheer")
    local btnEnabled = true
    if cheerToOther and cheerToOther.uid == uid and cheerToOther.et > base.serverTime then
        btnStr = getlocal("activity_ADinner_lb_btnCheering")
        btnEnabled = false
    end
    local cheerBtn = G_addBtn(backsprite, self.layerNum, ccp(btnX, btnY), "", "newUI_btn6.png", "newUI_btn6.png", cheerFunc, {anchorCcp=ccp(0.5, 0.5), childNum=2, touchNum=3})
    cheerBtn:setScaleX(btnW/G_getW(cheerBtn))
    cheerBtn:setScaleY(40/G_getH(cheerBtn))
    cheerBtn:setEnabled(btnEnabled)

    local cheerLb = G_addLb(backsprite, ccp(btnX, btnY), btnStr, G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=3})

end