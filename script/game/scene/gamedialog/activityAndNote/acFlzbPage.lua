acFlzbPage={}

function acFlzbPage:new(parent)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.bgLayer=nil
	nc.parent=parent
	nc.dialogWidth=540
    nc.dialogHeight=700
	return nc
end

function acFlzbPage:init(layerNum,page)
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.page=page

	self:initTableView()

	return self.bgLayer
end

function acFlzbPage:initTableView()
	local vo=acFlzbVoApi:getAcVo()
	local skinId=vo.acCfg.baseSkinId[self.page]
    local skinCfg = baseSkinVoApi:getSkinCfgById(skinId)

    -- 皮肤名字
    G_addLb(self.bgLayer, ccp(270, self.dialogHeight - 25), getlocal(skinCfg.name), 26, {fColor=ccc3(183, 247, 255), anchorCcp=ccp(0.5, 0.5), childNum=1})

    --当前展示的皮肤图标（有预览功能）
    local skinIcon = CCSprite:createWithSpriteFrameName(skinCfg.pic)
    skinIcon:setAnchorPoint(ccp(0.5,0))
    skinIcon:setScale(1.2)
    skinIcon:setPosition(ccp(self.dialogWidth*0.5,self.dialogHeight - 330))
    self.bgLayer:addChild(skinIcon)

    if skinCfg.id then
        G_getMainBuildAddSkin(skinCfg.id,skinIcon)
    end

    local useAtt,useShipType = baseSkinVoApi:getUseAtt(skinId,0)
    local ownAtt,ownShipType,ownAtt2 = baseSkinVoApi:getOwnAtt(skinId,0)
    
    local nameSpace = 10--100
    local bgW = self.dialogWidth - nameSpace
    local bgH = self.dialogHeight - 360
    local fontSize = 18

    local nameUseLb=GetTTFLabelWrap(getlocal("baseSkin_att_use")..":",fontSize+2,CCSizeMake(self.dialogWidth-8,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    nameUseLb:setAnchorPoint(ccp(0,1))
    self.bgLayer:addChild(nameUseLb)
    nameUseLb:setColor(G_orangeBtnColor)
    nameUseLb:setPosition(ccp(4,bgH))
    bgH = bgH - nameUseLb:getContentSize().height
    --使用属性
    if useAtt then
        local showUseAtt = {}
        for k,v in pairs(useAtt) do
            table.insert(showUseAtt,{k,v,1})--1标识受shipType影响
        end
        local len = math.ceil(SizeOfTable(showUseAtt)/2)
        for idx=0,(len-1) do
            local showIndex
            local lineH = 0
            local perTb
            for i=1,2 do
                showIndex = idx * 2 + i
                if showIndex <= SizeOfTable(showUseAtt) then
                    local buffKey,buffValue = showUseAtt[showIndex][1],showUseAtt[showIndex][2]
                    local buffStrTb = G_getBuffDesc(buffKey,buffValue)
                    if buffStrTb then
                        local useAttValueLb=GetTTFLabel("+"..buffStrTb[2],fontSize)
                        local useAttLb=GetTTFLabel(buffStrTb[1],fontSize)
                        if i == 1 and showIndex == SizeOfTable(showUseAtt) then
                            if useAttLb:getContentSize().width + useAttValueLb:getContentSize().width > bgW then
                                useAttLb = GetTTFLabelWrap(buffStrTb[1],fontSize,CCSizeMake(bgW-useAttValueLb:getContentSize().width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                            end
                        else
                            if useAttLb:getContentSize().width + useAttValueLb:getContentSize().width > bgW/2 then
                                useAttLb = GetTTFLabelWrap(buffStrTb[1],fontSize,CCSizeMake(bgW/2-useAttValueLb:getContentSize().width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                            end
                        end
                        useAttLb:setAnchorPoint(ccp(0,1))
                        if i == 1 then
                            lineH = useAttLb:getContentSize().height + 5
                            useAttLb:setPosition(ccp(nameSpace, bgH))
                            perTb = {useAttLb,useAttValueLb}
                        else
                            if lineH < useAttLb:getContentSize().height + 5 then
                                lineH = useAttLb:getContentSize().height + 5
                                perTb[1]:setPositionY(bgH)
                                perTb[2]:setPositionY(bgH)
                            end
                            useAttLb:setPosition(ccp(nameSpace+bgW/2, bgH))
                        end
                        self.bgLayer:addChild(useAttLb)
                        useAttLb:setColor(G_textColor2)

                        useAttValueLb:setAnchorPoint(ccp(0,1))
                        useAttValueLb:setPosition(useAttLb:getPositionX()+useAttLb:getContentSize().width,useAttLb:getPositionY())
                        self.bgLayer:addChild(useAttValueLb)
                        useAttValueLb:setColor(G_ownedColor)                        
                    end
                end
            end
            bgH = bgH - lineH
        end

        if useShipType then
            local shipStr = ""
            for i=1,SizeOfTable(useShipType) do
                local nameStr
                if(useShipType[i]==1)then
                    nameStr=getlocal("tanke")
                elseif(useShipType[i]==2)then
                    nameStr=getlocal("jianjiche")
                elseif(useShipType[i]==3)then
                    nameStr=getlocal("zixinghuopao")
                else
                    nameStr=getlocal("huojianche")
                end
                if shipStr == "" then
                    shipStr = nameStr
                else
                    shipStr = shipStr..","..nameStr
                end
            end
            local shipTypeLb=GetTTFLabelWrap(getlocal("baseSkin_effectForShipType",{shipStr}),fontSize,CCSizeMake(bgW,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            shipTypeLb:setAnchorPoint(ccp(0,1))
            self.bgLayer:addChild(shipTypeLb)
            shipTypeLb:setColor(G_weakWarningColor)
            shipTypeLb:setPosition(ccp(nameSpace,bgH))
            bgH = bgH - shipTypeLb:getContentSize().height
        end
    else
        local noUseAttLb=GetTTFLabelWrap(getlocal("baseSkin_noAtt"),fontSize,CCSizeMake(bgW,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        noUseAttLb:setAnchorPoint(ccp(0,1))
        self.bgLayer:addChild(noUseAttLb)
        noUseAttLb:setColor(G_textColor2)
        noUseAttLb:setPosition(ccp(nameSpace,bgH))
        bgH = bgH - nameUseLb:getContentSize().height
    end
    if skinCfg and skinCfg.cmdCenter then
        local cmdLb=GetTTFLabelWrap(getlocal("baseSkin_changeBuildShow"),fontSize,CCSizeMake(bgW,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        cmdLb:setAnchorPoint(ccp(0,1))
        self.bgLayer:addChild(cmdLb)
        cmdLb:setColor(G_weakWarningColor)
        cmdLb:setPosition(ccp(nameSpace,bgH))
        bgH = bgH - cmdLb:getContentSize().height
    end
    

    local nameOwnLb=GetTTFLabelWrap(getlocal("baseSkin_att_own")..":",fontSize+2,CCSizeMake(self.dialogWidth-8,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    nameOwnLb:setAnchorPoint(ccp(0,1))
    self.bgLayer:addChild(nameOwnLb)
    nameOwnLb:setColor(G_orangeBtnColor)
    nameOwnLb:setPosition(ccp(4,bgH))
    bgH = bgH - nameOwnLb:getContentSize().height
    --拥有属性
    if ownAtt or ownAtt2 then
        local showOwnAtt = {}
        if ownAtt then
            for k,v in pairs(ownAtt) do
                table.insert(showOwnAtt,{k,v,1})--1标识受shipType影响
            end
        end
        if ownAtt2 then
            for k,v in pairs(ownAtt2) do
                table.insert(showOwnAtt,{k,v,0})
            end
        end

        local len = math.ceil(SizeOfTable(showOwnAtt)/2)
        for idx=0,(len-1) do
            local showIndex
            local lineH = 0
            local perTb
            for i=1,2 do
                showIndex = idx * 2 + i
                if showIndex <= SizeOfTable(showOwnAtt) then
                    local buffKey,buffValue = showOwnAtt[showIndex][1],showOwnAtt[showIndex][2]
                    local buffStrTb = G_getBuffDesc(buffKey,buffValue)
                    if buffStrTb and SizeOfTable(buffStrTb) > 0 then
                        local ownAttValueLb=GetTTFLabel("+"..buffStrTb[2],fontSize)
                        local ownAttLb=GetTTFLabel(buffStrTb[1],fontSize)
                        if i == 1 and showIndex == SizeOfTable(showOwnAtt) then
                            if ownAttValueLb:getContentSize().width + ownAttLb:getContentSize().width > bgW then
                                ownAttLb = GetTTFLabelWrap(buffStrTb[1],fontSize,CCSizeMake(bgW-ownAttValueLb:getContentSize().width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                            end
                        else
                            if ownAttValueLb:getContentSize().width + ownAttLb:getContentSize().width > bgW/2 then
                                ownAttLb = GetTTFLabelWrap(buffStrTb[1],fontSize,CCSizeMake(bgW/2-ownAttValueLb:getContentSize().width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                            end
                        end
                        ownAttLb:setAnchorPoint(ccp(0,1))
                        if i == 1 then
                            lineH = ownAttLb:getContentSize().height + 5
                            ownAttLb:setPosition(ccp(nameSpace, bgH))
                            perTb = {ownAttLb,ownAttValueLb}
                        else
                            if lineH < ownAttLb:getContentSize().height + 5 then
                                lineH = ownAttLb:getContentSize().height + 5
                                perTb[1]:setPositionY(bgH)
                                perTb[2]:setPositionY(bgH)
                            end
                            ownAttLb:setPosition(ccp(nameSpace + bgW/2, bgH))
                        end
                        self.bgLayer:addChild(ownAttLb)
                        ownAttLb:setColor(G_textColor2)

                        ownAttValueLb:setAnchorPoint(ccp(0,1))
                        ownAttValueLb:setPosition(ownAttLb:getPositionX()+ownAttLb:getContentSize().width,ownAttLb:getPositionY())
                        self.bgLayer:addChild(ownAttValueLb)
                        ownAttValueLb:setColor(G_ownedColor)
                    end
                end
            end
            bgH = bgH - lineH
        end
    else
        local noOwnAttLb=GetTTFLabelWrap(getlocal("baseSkin_noAtt"),fontSize,CCSizeMake(bgW,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        noOwnAttLb:setAnchorPoint(ccp(0,1))
        self.bgLayer:addChild(noOwnAttLb)
        noOwnAttLb:setColor(G_textColor2)
        noOwnAttLb:setPosition(ccp(nameSpace,bgH))
    end
end
