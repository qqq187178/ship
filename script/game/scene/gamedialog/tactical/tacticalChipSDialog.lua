--组件芯片详情小面板
tacticalChipSDialog=smallDialog:new()

function tacticalChipSDialog:new(tPos,chipIndex,chipId)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	self.dialogWidth=600
	self.dialogHeight=550
    self.tPos = tPos--组件位位置
    self.chipIndex = chipIndex--芯片位置
    self.chipId = chipId
    self.chipStatus = 1
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroImage.plist")--升级箭头
    G_ap("public/allianceDomain/allianceDomainImage2")
	return nc
end

function tacticalChipSDialog:init(layerNum)
	self.isTouch=nil
	self.layerNum=layerNum
	local function nilFunc()
	end
	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png", CCRect(134, 100, 2, 1),nilFunc)
	self.dialogLayer=CCLayer:create()
	self.bgLayer=dialogBg
	self.dialogHeight =self:showContent()
    self.bgSize=CCSizeMake(self.dialogWidth,self.dialogHeight)
	self.bgLayer:setContentSize(self.bgSize)
	self:show()
	self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)
	local function close()
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)
		return self:close()
	end
	
	local titleLb=GetTTFLabel(getlocal("tactical_chip_detail"),G_t4)
	titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight - 23))
	dialogBg:addChild(titleLb,1)

    local closeBtnItem = GetButtonItem("aD_close.png", "aD_closeDown.png", "aD_closeDown.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width,self.dialogHeight-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn)


	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
	touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
	touchDialogBg:setContentSize(G_VisibleSize)
	touchDialogBg:setOpacity(180)
	touchDialogBg:setPosition(ccp(0,0))
	self.dialogLayer:addChild(touchDialogBg)

	sceneGame:addChild(self.dialogLayer,layerNum)
	self.dialogLayer:setPosition(getCenterPoint(sceneGame))
	return self.dialogLayer
end

function tacticalChipSDialog:showContent()
    local isShared = false--是否是分享的芯片
    if self.chipId then
        isShared = true
    end

    local panelH = 40
    if isShared == false then
        local chipId,chipStatus = tacticalVoApi:getChipByPosAndIndex(self.tPos,self.chipIndex)
        if chipId and chipId ~= 0 then
            self.chipId = chipId
            self.chipStatus = chipStatus
        end
    end
    if self.chipId and self.chipId ~= 0 then
        local chipCfg = tacticalVoApi:getChipCfgById(self.chipId)
        local typeTbAfterSort = tacticalVoApi:getTypeTbBysortAddValueTb(chipCfg.attAll)
        local lineNum = math.ceil(SizeOfTable(typeTbAfterSort)/2)
        local titleBgSp = CCSprite:createWithSpriteFrameName("aD_bgLight.png")

        self.attBg=LuaCCScale9Sprite:createWithSpriteFrameName("aD_black.png",CCRect(9,9,2,2),function()end)
        self.attBg:setAnchorPoint(ccp(0.5,0))
        self.attBg:setContentSize(CCSizeMake(self.dialogWidth - 4,lineNum * 100 + 40 + 50))
        self.attBg:setPosition(ccp(self.dialogWidth/2,panelH))
        self.bgLayer:addChild(self.attBg)

        titleBgSp:setAnchorPoint(ccp(0.5,0))
        titleBgSp:setPosition(ccp(self.attBg:getContentSize().width/2,self.attBg:getContentSize().height-50))
        self.attBg:addChild(titleBgSp)

        local lbDescription=GetTTFLabelWrap(getlocal("tactical_chip_attTip"),G_subTitleSize,CCSize(self.dialogWidth - 40, 0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
        lbDescription:setAnchorPoint(ccp(0.5,0))
        lbDescription:setPosition(titleBgSp:getPositionX(),titleBgSp:getPositionY()+10)
        self.attBg:addChild(lbDescription)
        lbDescription:setColor(G_subTitleColor)

        panelH = panelH + self.attBg:getContentSize().height + 10
        

        local singW = (self.dialogWidth - 40)/2
        local curValueStr,nextValueStr
        local iconSize = 80
        local posX = 20
        local posY = titleBgSp:getPositionY() - 20 - (iconSize+20)/2
        for i=1,SizeOfTable(typeTbAfterSort) do
            local valueType = typeTbAfterSort[i]
            local name,pic,picBg = tacticalVoApi:getAddValueInfo(valueType)

            local icon
            if picBg then
                icon = CCSprite:createWithSpriteFrameName(picBg)
                local addIcon = CCSprite:createWithSpriteFrameName(pic)
                addIcon:setAnchorPoint(ccp(0.5,0.5))
                addIcon:setPosition(getCenterPoint(icon))
                icon:addChild(addIcon)
            else
                icon = CCSprite:createWithSpriteFrameName(pic)
            end
            icon:setScale(iconSize/icon:getContentSize().width)
            icon:setPosition(ccp(posX+iconSize/2,posY))
            self.attBg:addChild(icon)

            local nameLb = GetTTFLabel(getlocal(name),20)
            nameLb:setColor(G_ColorBlue)
            nameLb:setAnchorPoint(ccp(0,0.5))
            nameLb:setPosition(posX+iconSize+10,posY+20)
            self.attBg:addChild(nameLb)
            
            if valueType=="first" or valueType=="troopsAdd" or valueType=="arp" or valueType=="armor" then --先手值和带兵量不是百分比
                curValueStr=(chipCfg.attAll[valueType] or 0)
            else
                curValueStr=((chipCfg.attAll[valueType] or 0)*100).."%"
            end

            local valueLb = GetTTFLabel("+"..curValueStr,20)
            valueLb:setAnchorPoint(ccp(0,0.5))
            valueLb:setPosition(nameLb:getPositionX(),posY-20)
            self.attBg:addChild(valueLb)

            if i % 2 == 0 then
                posX = 20
                posY = posY - (iconSize+20)
            else
                posX = posX + singW
            end
        end
        
        local chipIcon = tacticalVoApi:getChipIconById(self.chipId,self.chipStatus)
        chipIcon:setAnchorPoint(ccp(0,0.5))
        chipIcon:setPosition(ccp(22,panelH + chipIcon:getContentSize().height/2))
        self.bgLayer:addChild(chipIcon)
        
        local startX = chipIcon:getPositionX()+chipIcon:getContentSize().width + 20
        local cName,cNameColor = tacticalVoApi:getChipNameById(self.chipId)
        local chipNameLb = GetTTFLabel(cName,G_subTitleSize)
        chipNameLb:setAnchorPoint(ccp(0,1))
        chipNameLb:setPosition(ccp(startX, panelH + chipIcon:getContentSize().height-10))
        self.bgLayer:addChild(chipNameLb)
        chipNameLb:setColor(cNameColor)
        

        if self.chipStatus ~= 1 then
            local statusLb = GetTTFLabel("("..getlocal("not_activated")..")",G_t12)
            statusLb:setAnchorPoint(ccp(0,0.5))
            statusLb:setPosition(ccp(chipNameLb:getPositionX() + chipNameLb:getContentSize().width + 5, chipNameLb:getPositionY() - chipNameLb:getContentSize().height * 0.5))
            self.bgLayer:addChild(statusLb)
            statusLb:setColor(G_ColorRed)
        end

        local chipStrong = 0
        if self.chipStatus == 1 then
            chipStrong = tacticalVoApi:getChipStrongByChipId(self.chipId)
        end
        local chipStrongLb = GetTTFLabel(getlocal("tactical_chip_strong")..":"..chipStrong,G_t5)
        chipStrongLb:setAnchorPoint(ccp(0,0))
        chipStrongLb:setPosition(ccp(startX, panelH+10))
        self.bgLayer:addChild(chipStrongLb)

        if isShared == false and self.chipStatus == 1 then
            local function onShare()
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                --分享
                local hasAlliance=allianceVoApi:isHasAlliance()
                if hasAlliance==false then
                    local sender=playerVoApi:getUid()
                    local senderName=playerVoApi:getPlayerName()
                    base.lastSendTime=base.serverTime
                    local message=getlocal("tactical_chip_shareMessage",{senderName})
                    local params=playerVoApi:getPlayerDataForChatMsg(1,2,message)
                    params["chipId"]= self.chipId

                    chatVoApi:sendChatMessage(1,sender,senderName,0,"",params)
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tactical_chip_share_sucess"),28)
                else
                    local function sendReportHandle(tag,object)
                        base.lastSendTime=base.serverTime
                        local channelType=tag or 1
                        local sender=playerVoApi:getUid()
                        local senderName=playerVoApi:getPlayerName()

                        local message=getlocal("tactical_chip_shareMessage",{senderName})
                        local params=playerVoApi:getPlayerDataForChatMsg(channelType,2,message)
                        params["chipId"]= self.chipId
                        local aid=playerVoApi:getPlayerAid()
                        if channelType==1 then
                            chatVoApi:sendChatMessage(1,sender,senderName,0,"",params)
                        elseif aid then
                            chatVoApi:sendChatMessage(aid+1,sender,senderName,0,"",params)
                        end
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tactical_chip_share_sucess"),28)
                    end
                    require "luascript/script/game/scene/gamedialog/allianceDialog/allianceSmallDialog"
                    allianceSmallDialog:selectChannelDialog("PanelHeaderPopup.png",CCSizeMake(450,350),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,self.layerNum+1,sendReportHandle)
                end
            end
            local shareItem=GetButtonItem("rebel_shareBtn.png","rebel_shareBtn_down.png","rebel_shareBtn_down.png",onShare)
            local shareBtn=CCMenu:createWithItem(shareItem)
            shareBtn:setTouchPriority(-(self.layerNum-1)*20-3)
            shareBtn:setPosition(self.dialogWidth - shareItem:getContentSize().width/2 - 15,chipIcon:getPositionY())
            self.bgLayer:addChild(shareBtn)
        end

        panelH = panelH + chipIcon:getContentSize().height + 60
    end
    return panelH
end

function tacticalChipSDialog:tick()  
end

function tacticalChipSDialog:dispose()
    G_rp("public/allianceDomain/allianceDomainImage2")
	self.dialogWidth=nil
	self.dialogHeight=nil
    self.tPos = nil
    self.chipIndex = nil
    self.chipId = nil
    self.chipStatus = nil
	self = nil
end
