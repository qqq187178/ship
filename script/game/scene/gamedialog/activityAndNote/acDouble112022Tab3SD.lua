-- 双11 页签三对应的弹板
acDouble112022Tab3SD=newSmallDialog:new()

function acDouble112022Tab3SD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    self.sendTime=10
    self.normalHeight = G_getLS(160,200)
    self.expandIdx={}
    self.getLb = nil
    self.updateTs=nil--刷新时间戳，取最近的时间戳(红包过期刷新)
    self.cdLbTb = nil--红包倒计时table
    self.showShareList = nil--当前展示的分享礼包集合
    self.rewardIconTab = {} -- 存储所有任务icon

	return nc
end

function acDouble112022Tab3SD:initContent()
    self:initView()

    base:addNeedRefresh(self)
end

function acDouble112022Tab3SD:initView()
    local fontSize = G_getLS(22,20)
    -- 领取次数
    local num1,num2 = acDouble112019VoApi:getShareNum()
    self.getLb = G_addWrapLb(self.bgLayer, ccp(self.dialogWidth*0.5, self.dialogHeight - 50), getlocal("ac_double112019_getShared",{num1,num2}), G_getLS(20,18), self.dialogWidth-20,{anchorCcp=ccp(0.5,1),lbType="center"})

    -- i
    local function touch33(...)
        local td=smallDialog:new()
        local tabStr = nil 
        tabStr ={"\n",getlocal("ac_double112019_tab3_info4"),"\n",getlocal("ac_double112019_tab3_info3"),"\n",getlocal("ac_double112019_tab3_info2"),"\n",getlocal("ac_double112019_tab3_info1"),"\n"}
        if acDouble112019VoApi:isVer2021() == true then
            tabStr ={"\n",getlocal("ac_double112021_tab3_info4"),"\n",getlocal("ac_double112021_tab3_info3"),"\n",getlocal("ac_double112021_tab3_info2"),"\n",getlocal("ac_double112021_tab3_info1"),"\n"}
        end
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch33,1,nil,0)
    menuItemDesc:setAnchorPoint(ccp(1,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(self.dialogWidth-25,self.getLb:getPositionY()-self.getLb:getContentSize().height * 0.5))
    self.bgLayer:addChild(menuDesc,55)  
    
    -- 分享礼包的部分
    self:showSharePanel()
    local tvY = self.shareBg:getPositionY()+10
    local tvH = self.dialogHeight - 50 - tvY

    self.showShareList = acDouble112019VoApi:getShareList()

    -- 没有礼包的一行描述
    self.noNumLb = G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2, tvY+tvH/2), getlocal("ac_double112019_noShared"), fontSize, self.dialogWidth,{anchorCcp=ccp(0.5, 0.5),lbType="center"})
    if self.showShareList and SizeOfTable(self.showShareList) > 0 then
        self.noNumLb:setVisible(false)
    end
    
    self.cdLbTb = {}
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.dialogWidth,self.getLb:getPositionY()-G_getH(self.getLb)-15-self.shareBg:getPositionY()),nil)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(ccp(0, tvY))
    self.bgLayer:addChild(self.tv)
end

function acDouble112022Tab3SD:showSharePanel()
    if self.shareBg then
        self.shareBg:removeAllChildrenWithCleanup(true)
        self.shareBg:removeFromParentAndCleanup(true)
        self.shareBg = nil
    end
    local function nilFunc()
    end
    self.shareBg = G_addSp(self.bgLayer, ccp(self.dialogWidth/2, 20), "ac_double112022_giftBg.png", {anchorCcp=ccp(0.5,0), layerNum=self.layerNum, touchNum=5})
    -- 标题
    G_addLb(self.shareBg, ccp(G_getW(self.shareBg)/2, G_getH(self.shareBg)-15), getlocal("ac_double112019_shareBtn"), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5)})

    local bgW,bgH = G_getW(self.shareBg), G_getH(self.shareBg)

    local acVo = acDouble112019VoApi:getAcVo()
    local fontSize = G_getLS(20, 18)
    --可分享礼包次数
    local botLbX = 10
    local lbW = 355
    local canShareNum = math.floor(acVo.charge/acVo.needRecharge)
    if acDouble112019VoApi:isVer2021() == true then
        canShareNum = canShareNum + math.floor(acVo.spendGem/acVo.needCost)
    end
    local shareTipLb = G_addWrapLb(self.shareBg, ccp(botLbX, G_getH(self.shareBg)-35), getlocal("ac_double112019_shareDesc",{acVo.needRecharge}), fontSize, lbW,{anchorCcp=ccp(0, 1),lbType="left"})
    local shareNumLb = G_addWrapLb(self.shareBg, ccp(botLbX, shareTipLb:getPositionY()-G_getH(shareTipLb)-5), getlocal("ac_double112019_shareNum",{acVo.charge,acVo.shareNum,canShareNum}), fontSize, lbW,{anchorCcp=ccp(0, 1),lbType="left"})

    -- 分享按钮
    local function shareHandler(tag,object)
        local function drawBigFun(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret==true and sData.data.double112019 then
                self.sendTime=0
                acDouble112019VoApi:updateData(sData.data.double112019)
                self:updateUI()
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("shareSuccess"),30)

                local vo=acDouble112019VoApi:getAcVo()
                -- local info=sData.data.redbaginfo
                -- local cost=vo.consumeTb[ info[6] ]
                local sendStr=getlocal("ac_double112019_lab17")
                local params=playerVoApi:getPlayerDataForChatMsg(3,2,sendStr)
                params.double112019=1
                params.double112019Ts=math.min(vo.et,base.serverTime+vo.shareTime)
                params.sendStr=sendStr
                -- params.playerId=info[2]
                -- params.id=info[1]
                -- params.goldNum=cost
                local aid=playerVoApi:getPlayerAid()
                if aid~=0 then
                    chatVoApi:sendChatMessage(aid+1,playerVoApi:getUid(),G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),0,sendStr,params)
                end
            end
        end
        local function sendShareGift()
            socketHelper:double112019PanicBuying(drawBigFun,"sendbag")
        end

        --5秒限制
        if self.sendTime<5 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_sgshape_five_error"),30)
            do return end
        end

        local aid=playerVoApi:getPlayerAid()
        if aid==0 then
            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("ac_double112019_lab14"),nil,self.layerNum+1)
        else
            sendShareGift()
        end
    end

    local function goRecharge()
        vipVoApi:showRechargeDialog(self.layerNum+1)
    end

    local btnX = bgW - 5
    local btnY = 5
    local shareItem
    if canShareNum > acVo.shareNum then
        shareItem = G_addBtn(self.shareBg, self.layerNum, ccp(btnX, btnY), getlocal("ac_double112019_shareBtn"), "newUI_btn4.png", "newUI_btn4.png", shareHandler, {touchNum=6, anchorCcp=ccp(1, 0)})
    else
        shareItem = G_addBtn(self.shareBg, self.layerNum, ccp(btnX, btnY), getlocal("ac_anniversary2_btn_gocharge"), "newUI_btn5.png", "newUI_btn5.png", goRecharge, {touchNum=6, anchorCcp=ccp(1, 0)})
    end
    -- 可以分享的礼盒数量
    local boxIconY = btnY + G_getH(shareItem) + 5
    local boxPic = G_addSp(self.shareBg, ccp(btnX-G_getW(shareItem)/2, boxIconY), "ac_double112022_giftIcon.png", {scale=0.5, anchorCcp=ccp(1, 0)})
    
    self.boxNum = G_addLb(boxPic, ccp(G_getW(boxPic) + 5, 5), "x"..(canShareNum-acVo.shareNum), 20/0.5, {anchorCcp=ccp(0, 0)})
end

function acDouble112022Tab3SD:eventHandler( handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        if self.showShareList then
            return SizeOfTable(self.showShareList)+1
        end
        return 0
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        if self.showShareList and idx < SizeOfTable(self.showShareList) then
            if self.expandIdx["k"..idx]~=nil then
                tmpSize=CCSizeMake(self.dialogWidth,self:getExpandHeight(idx))
            else
                tmpSize=CCSizeMake(self.dialogWidth,self.normalHeight)
            end
        else
            tmpSize=CCSizeMake(self.dialogWidth,G_VisibleSizeHeight-230-self.shareBg:getPositionY()-self.normalHeight)
        end
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        if self.showShareList and idx < SizeOfTable(self.showShareList) then
            self:loadCCTableViewCell(cell,idx)
        end
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

function acDouble112022Tab3SD:loadCCTableViewCell(cell,idx)
    local expanded=false
    local cellW = self.dialogWidth
    local cellH
    if self.expandIdx["k"..idx]==nil then
        expanded=false
        cellH = self.normalHeight
    else
        expanded=true
        cellH = self:getExpandHeight(idx)
    end
    cell:setContentSize(CCSizeMake(cellW, cellH))

    local function cellClick(hd,fn,idx)
        self:cellClick(idx)
    end
    local cellBg = "newCellBg.png"
    local btnPic = "newUI_btn2.png"
    local btnPic1 = "newUI_btn2.png"

    local backSprie = G_addScale9Sp(cell, ccp(cellW/2, cellH), cellBg, CCRect(15,57,1,1), CCSizeMake(cellW-10, self.normalHeight-4), {anchorCcp=ccp(0.5,1), chilNum=1, opacity=255, layerNum=self.layerNum, touchNum=3, callFun=cellClick})
    backSprie:setTag(1000+idx)
    backSprie:setIsSallow(false)
    -- 标题条
    local temp = G_addSp(backSprie, ccp(5,G_getH(backSprie)-5), "ac_double112021_tasknameBg.png", {anchorCcp=ccp(0,1)})

    local acVo = acDouble112019VoApi:getAcVo()
    local showData = self.showShareList[idx+1]
    local sharerList = showData[7]
    local endTs = showData[6]
    local sharername = showData[3]
    local shareUid = showData[2]
    local shareId = showData[1]

    local isMyShared = false--是否是玩家本人分享的
    local uid = playerVoApi:getUid()
    if shareUid == uid then
        isMyShared = true
        sharername = getlocal("ac_double112019_sharerFromMy")
    end

    local isGetGift = false--是否抢过该红包
    local isGetAllGift = false--是否所有的红包都抢完
    if sharerList then
        if SizeOfTable(sharerList) >= acVo.getNum then
            isGetAllGift = true
        end 
        for k,v in pairs(sharerList) do
            if v and v[1] == uid then
                isGetGift = true
                break
            end
        end
    end

    if self.updateTs == nil or self.updateTs > endTs then
        self.updateTs = endTs
    end

    local function showRewardDetail(object, name, tag)
        local awardTab=acDouble112019VoApi:getShareGiftRewardTb()
        if awardTab then
            G_showReward_new(self.layerNum+1, CCSizeMake(600, 500), nil, nil, {}, {awardTab},getlocal("super_weapon_challenge_reward_preview"),nil,nil,true)
        end
    end
 
    local fontSize = G_getLS(20,18)
    local giftIconX = 50
    local giftIconY = 50
    local giftIcon = G_addSp(backSprie, ccp(giftIconX, giftIconY), "ac_double112022_iconGift.png", {anchorCcp=ccp(0.5, 0.5), layerNum=self.layerNum, touchNum=4, childNum=2, callFun=showRewardDetail, scale=0.7})
    G_addSp(backSprie, ccp(giftIconX, giftIconY), "iconBg_blue.png", {anchorCcp=ccp(0.5, 0.5), layerNum=self.layerNum, touchNum=1, childNum=1, scale=0.8})

    -- cd时间
    local cdLb=G_addWrapLb(backSprie, ccp(giftIconX*2, backSprie:getContentSize().height-50), getlocal("ac_double112019_shareEndLb",{GetTimeStrForFleetSlot(endTs-base.serverTime)}), fontSize, 410,{anchorCcp=ccp(0, 1),lbType="left"})
    table.insert(self.cdLbTb,{cdLb,endTs})

    -- 领取数量
    local numLb=G_addWrapLb(backSprie, ccp(giftIconX*2, cdLb:getPositionY()-cdLb:getContentSize().height-10), getlocal("ac_double112019_getSharedNum",{SizeOfTable(sharerList),acVo.getNum}), fontSize, 315,{anchorCcp=ccp(0, 1),lbType="left"})
    numLb:setColor(G_ColorBlue)

    -- 分享者名字
    local sharerNameLb=G_addWrapLb(temp, ccp(5, temp:getContentSize().height-5), getlocal("ac_double112019_shareFrom",{sharername}), fontSize, 315,{anchorCcp=ccp(0, 1),lbType="left"})    
    sharerNameLb:setColor(G_ColorBlue)

    --进度
    local per = SizeOfTable(sharerList)/acVo.getNum
    if per < 0 then
        per = 0
    end

    if per > 1 then
        per = 1
    end
    AddProgramTimer(backSprie,ccp(126+giftIconX*2,20),21,22,nil,"newUI_proBkg2.png", "newUI_pro2.png",23,1,1,nil,22)
    local timerSpriteLv = backSprie:getChildByTag(21)
    timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
    timerSpriteLv:setPercentage(per * 100)

    local function getSharedFun(fn,data)
        local ret,sData = base:checkServerData(data)
        if ret==true and sData.data.double112019 then
            acDouble112019VoApi:updateData(sData.data.double112019)
            self:updateUI()
            if sData.data.double112019.r then
                FormatItem2(sData.data.double112019.r,true,true)
            end
        end
    end

    local btnStr = getlocal("ac_double112019_getSharedGift1")
    if isGetGift == true then
        btnStr = getlocal("ac_double112019_getSharedGift2")
    elseif isGetAllGift == true then
        btnStr = getlocal("ac_double112019_getSharedGift3")
    end
    
    --抢红包
    local function getSharedGift()
        if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            if base.serverTime >= endTs then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage30801"),30)
                do return end
            end
                    
            if isGetAllGift == true then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage30802"),30)
                do return end
            end

            if isGetGift == true then
                do return end
            end

            local num1,num2 = acDouble112019VoApi:getShareNum()
            if num1 >= num2 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_double112019_getSharedMaxTip"),30)
                do return end
            end

            socketHelper:double112019GetShared(getSharedFun,shareId)
        end
    end
    local getItem=G_addBtn(backSprie, self.layerNum, ccp(G_getW(backSprie)-15, 15), btnStr,btnPic,btnPic1, getSharedGift, {touchNum=4, anchorCcp=ccp(1, 0), lbTag=101, fsize=fontSize})
    if isGetGift == true or isGetAllGift == true or base.serverTime >= endTs then
        getItem:setEnabled(false)
        local getLb = tolua.cast(getItem:getChildByTag(101),"CCLabelTTF")
        if getLb then
            getLb:setColor(ccc3(0, 0, 0))
        end
    end 

    if expanded==true then --显示展开信息
        local expandedH = self:getExpandHeight(idx) - self.normalHeight + 10
        local function touchHander()
        end
        local exBg=LuaCCScale9Sprite:createWithSpriteFrameName("ac_double112019_expandBg.png",CCRect(26, 28, 1, 2),touchHander)
        exBg:setAnchorPoint(ccp(0,0))
        exBg:setContentSize(CCSize(cellW-10,expandedH))
        exBg:setPosition(ccp(5,0))
        exBg:setTag(2)
        cell:addChild(exBg)
        self:exbgCellForId(sharerList,exBg,idx)
    end
end

--点击了cell或cell上某个按钮
function acDouble112022Tab3SD:cellClick(idx)
    local cellIndex = idx-1000
    if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
        PlayEffect(audioCfg.mouseClick)
        self.updateTs = nil
        self.cdLbTb = {}
        if self.expandIdx["k"..cellIndex]==nil then
            self.expandIdx["k"..cellIndex]=cellIndex
            self.tv:openByCellIndex(cellIndex,self.normalHeight)
        else
            self.expandIdx["k"..cellIndex]=nil
            self.tv:closeByCellIndex(cellIndex,self:getExpandHeight(cellIndex))
            -- 隐藏任务icon
            if self.rewardIconTab and self.rewardIconTab[cellIndex+1] then
                for k,v in pairs(self.rewardIconTab[cellIndex+1]) do
                    local icon=tolua.cast(v,"CCSprite")
                    if icon then
                        icon:runAction(CCFadeOut:create(0.4))
                    end
                end
            end
        end
    end
end

function acDouble112022Tab3SD:getExpandHeight(idx)
    local showData = self.showShareList[idx+1]
    if showData and showData[7] and SizeOfTable(showData[7]) > 0 then
        return self.normalHeight + math.ceil(SizeOfTable(showData[7])/2) * G_getLS(60,80)
    end
    return self.normalHeight + G_getLS(60,80)
end


function acDouble112022Tab3SD:exbgCellForId(sharerList,exBg,idx)
    local fontSize = G_getLS(20,18)
    if sharerList and SizeOfTable(sharerList) > 0 then
        local reSpace = 60--奖励图标占用宽度
        local hangH = G_getLS(60,80)--每一行的高度
        local space = 2--奖励图标和文字之间的间隔
        local leftX,rightX = exBg:getContentSize().width * 0.5 - reSpace*0.5,exBg:getContentSize().width - reSpace*0.5
        local getX,getY = leftX,exBg:getContentSize().height - 10 - hangH*0.5
        local getW
        local hangIndex = 1
        local function barHander()
        end
        local rewardIconTb = {}
        for i=1,SizeOfTable(sharerList) do
            local re,isF = acDouble112019VoApi:getShareGiftByIndex(sharerList[i][3])
            -- print("~~~~~~~exbgCellForId: ", i, sharerList[i][3], re, isF)
            if re then
                -- G_dayin(re)
                if i % 2 ~= 0 and hangIndex % 2 == 0 then
                    local barBg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_double112019_expandBar.png",CCRect(39, 24, 2, 2),barHander)
                    barBg:setAnchorPoint(ccp(0,0.5))
                    barBg:setContentSize(CCSize(exBg:getContentSize().width,hangH))
                    barBg:setPosition(ccp(0,getY))
                    exBg:addChild(barBg)
                end
                local rewardSp = G_getItemIcon(re,100,true,self.layerNum)
                rewardSp:setAnchorPoint(ccp(0.5,0.5))
                exBg:addChild(rewardSp)
                if isF then
                    local flickerSp = G_addRectFlicker(rewardSp,1.4,1.4)
                    table.insert(rewardIconTb,flickerSp)
                end
                rewardSp:setScale(0.4)
                table.insert(rewardIconTb,rewardSp)

                local numLb = GetTTFLabel("x"..re.num,18)
                numLb:setAnchorPoint(ccp(0,0.5))
                numLb:setColor(G_ColorBlue)
                exBg:addChild(numLb)
                
                getW = exBg:getContentSize().width*0.5-reSpace - space*4 - numLb:getContentSize().width
                local getLb=GetTTFLabel(getlocal("ac_double112019_sharerGet",{sharerList[i][2]}),fontSize)
                if getLb:getContentSize().width > getW then
                    getLb=GetTTFLabelWrap(getlocal("ac_double112019_sharerGet",{sharerList[i][2]}),fontSize,CCSizeMake(getW,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                    getLb:setAnchorPoint(ccp(0,0.5))
                    if i % 2 == 0 then
                        getLb:setPosition(exBg:getContentSize().width*0.5+space,getY)
                    else
                        getLb:setPosition(space,getY)
                    end
                else
                    local moveX = (getW - getLb:getContentSize().width) * 0.5
                    getLb:setAnchorPoint(ccp(0,0.5))
                    if i % 2 == 0 then
                        getLb:setPosition(exBg:getContentSize().width*0.5+space+moveX,getY)
                    else
                        getLb:setPosition(space+moveX,getY)
                    end
                end
                exBg:addChild(getLb)
                getLb:setColor(G_ColorBlue)

                rewardSp:setPosition(ccp(getLb:getPositionX()+getLb:getContentSize().width + space + reSpace*0.5,getY))
                numLb:setPosition(ccp(rewardSp:getPositionX() + reSpace *0.5 +space,getY))

                if i % 2 == 0 then
                    getY = getY - hangH
                    hangIndex = hangIndex + 1
                end
            end
        end
    else
        local noLb=GetTTFLabelWrap(getlocal("ac_double112019_no_getShared"),fontSize,CCSizeMake(exBg:getContentSize().width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        noLb:setAnchorPoint(ccp(0.5,0.5))
        noLb:setPosition(ccp(exBg:getContentSize().width*0.5,(exBg:getContentSize().height-10) * 0.5))
        exBg:addChild(noLb)
        noLb:setColor(G_ColorBlue)
    end
end

function acDouble112022Tab3SD:tick()
    self.sendTime=self.sendTime+1
    if self.updateTs and base.serverTime > self.updateTs then
        self:updateUI()
    elseif self.cdLbTb then
        for k,v in pairs(self.cdLbTb) do
            if v and v[1] and v[2] and v[2] >= base.serverTime then
                tolua.cast(v[1],"CCLabelTTF"):setString(getlocal("ac_double112019_shareEndLb",{GetTimeStrForFleetSlot(v[2]-base.serverTime)}))
            end
        end
    end
end

function acDouble112022Tab3SD:updateUI()
    self.updateTs = nil
    self.cdLbTb = {}
    
    local acVo = acDouble112019VoApi:getAcVo()
    if acVo and activityVoApi:isStart(acVo)==true then
        self.showShareList = acDouble112019VoApi:getShareList()
        if self.showShareList and SizeOfTable(self.showShareList) > 0 then
            self.noNumLb:setVisible(false)
        else
            self.noNumLb:setVisible(true)
        end
        self:showSharePanel()
        if self.tv then
            self.tv:setViewSize(CCSizeMake(self.dialogWidth,self.getLb:getPositionY()-G_getH(self.getLb)-10-self.shareBg:getPositionY()-10))
            self.tv:setPositionY(self.shareBg:getPositionY()+10)
            self.tv:reloadData()
        end
        --刷新今日领取红包数量
        if self.getLb then
            local num1,num2 = acDouble112019VoApi:getShareNum()
            self.getLb:setString(getlocal("ac_double112019_getShared",{num1,num2}))
        end
        if self.boxNum then
            local canShareNum = math.floor(acVo.charge/acVo.needRecharge)
            if acDouble112019VoApi:isVer2021() == true then
                canShareNum = canShareNum + math.floor(acVo.spendGem/acVo.needCost)
            end
            self.boxNum:setString("x"..(canShareNum - acVo.shareNum))
        end
    end
end


function acDouble112022Tab3SD:dispose()
    self.layerNum = nil
    if self.bgLayer and tolua.cast(self.bgLayer, "LuaCCScale9Sprite") then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    base:removeFromNeedRefresh(self)
    self.sendTime=nil
    self.normalHeight = nil
    self.expandIdx=nil
    self.getLb = nil
    self.updateTs=nil--刷新时间戳，取最近的时间戳(红包过期刷新)
    self.cdLbTb = nil--红包倒计时table
    self.showShareList = nil--当前展示的分享礼包集合
    self.rewardIconTab = nil -- 存储所有任务icon

    self = nil
end