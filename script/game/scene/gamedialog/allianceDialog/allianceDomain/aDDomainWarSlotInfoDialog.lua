aDDomainWarSlotInfoDialog=commonDialog:new()

function aDDomainWarSlotInfoDialog:new(slotVo)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.contentTv = nil
    nc.fleetSlotVo = slotVo
    nc.statusInfo = nil

    return nc
end

function aDDomainWarSlotInfoDialog:initTableView()

    self.panelLineBg:setVisible(false)

    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.contentTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight-90-40),nil)
    self.contentTv:setAnchorPoint(ccp(0,0))
    self.contentTv:setPosition(ccp(0,35))
    self.contentTv:setTableViewTouchPriority(-(self.layerNum-1)*20-2)
    self.contentTv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.contentTv,2)  

    local function requestCallBack(info)
        self.statusInfo = info
        if self.contentTv then
            self.contentTv:reloadData()
        end
    end
    allianceDomainVoApi:requestDomainWarSlotInfo(requestCallBack,self.fleetSlotVo.slotId)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function aDDomainWarSlotInfoDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 2
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        if idx==0 then
            tmpSize = CCSizeMake(G_VisibleSizeWidth,158)
        else
            tmpSize = CCSizeMake(G_VisibleSizeWidth,720)
        end
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
            
        local cellWidth = G_VisibleSizeWidth
        local cellHeight = 0
        local fontColor = ccc3(140,221,255)
        local fontSize = 22
        if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
            fontSize = 20
        end

        if idx==0 then
            cellHeight = 158
            local posX = 40
            local posY = cellHeight - 10

            local aNameLb = GetTTFLabel(getlocal("allianceDomain_war_slot_target_alliance")..":",fontSize)
            aNameLb:setAnchorPoint(ccp(0,1))
            aNameLb:setPosition(posX,posY)
            aNameLb:setColor(fontColor)
            cell:addChild(aNameLb)

            local aNameValueLb = GetTTFLabelWrap(self.fleetSlotVo.allianceName,fontSize,CCSizeMake(G_VisibleSizeWidth-aNameLb:getContentSize().width-posX*2-5,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            aNameValueLb:setAnchorPoint(ccp(0,0.5))
            aNameValueLb:setPosition(aNameLb:getPositionX()+aNameLb:getContentSize().width+5,aNameLb:getPositionY()-aNameLb:getContentSize().height/2)
            cell:addChild(aNameValueLb)

            posY = posY - aNameLb:getContentSize().height - 10

            local aBuildLb = GetTTFLabel(getlocal("allianceDomain_war_slot_target_build")..":",fontSize)
            aBuildLb:setAnchorPoint(ccp(0,1))
            aBuildLb:setPosition(posX,posY)
            aBuildLb:setColor(fontColor)
            cell:addChild(aBuildLb)

            local aBuildValueLb = GetTTFLabelWrap(allianceDomainVoApi:getBuildingNameByType(tonumber(RemoveFirstChar(self.fleetSlotVo.mType)),self.fleetSlotVo.level),fontSize,CCSizeMake(G_VisibleSizeWidth-aBuildLb:getContentSize().width-posX*2-5,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            aBuildValueLb:setAnchorPoint(ccp(0,0.5))
            aBuildValueLb:setPosition(aBuildLb:getPositionX()+aBuildLb:getContentSize().width+5,aBuildLb:getPositionY()-aBuildLb:getContentSize().height/2)
            cell:addChild(aBuildValueLb)

            posY = posY - aBuildLb:getContentSize().height - 10

            -- 状态
            local statusLb = GetTTFLabel(getlocal("allianceDomain_war_slot_status")..":",fontSize)
            statusLb:setAnchorPoint(ccp(0,1))
            statusLb:setPosition(posX,posY)
            statusLb:setColor(fontColor)
            cell:addChild(statusLb)

            local statusStr = ""
            if self.statusInfo then
                statusStr = getlocal("allianceDomain_war_slot_status_"..self.statusInfo.status)
            end
            local statusValueLb = GetTTFLabelWrap(statusStr,fontSize,CCSizeMake(G_VisibleSizeWidth-statusLb:getContentSize().width-posX*2-5,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            statusValueLb:setAnchorPoint(ccp(0,0.5))
            statusValueLb:setPosition(statusLb:getPositionX()+statusLb:getContentSize().width+5,statusLb:getPositionY()-statusLb:getContentSize().height/2)
            cell:addChild(statusValueLb)

            posY = posY - statusLb:getContentSize().height - 10

            if self.statusInfo and self.statusInfo.status~=0 then
                -- 累积伤害
                local damageLb = GetTTFLabel(getlocal("allianceDomain_war_slot_damage")..":",fontSize)
                damageLb:setAnchorPoint(ccp(0,1))
                damageLb:setPosition(posX,posY)
                damageLb:setColor(fontColor)
                cell:addChild(damageLb)

                local damageStr = ""
                if self.statusInfo then
                    damageStr = self.statusInfo.score
                end
                local damageValueLb = GetTTFLabelWrap(damageStr,fontSize,CCSizeMake(G_VisibleSizeWidth-damageLb:getContentSize().width-posX*2-5,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                damageValueLb:setAnchorPoint(ccp(0,0.5))
                damageValueLb:setPosition(damageLb:getPositionX()+damageLb:getContentSize().width+5,damageLb:getPositionY()-damageLb:getContentSize().height/2)
                cell:addChild(damageValueLb)
            end
        else
            cellHeight = 720

            local panelLineBg = LuaCCScale9Sprite:createWithSpriteFrameName("panelLineBg.png",CCRect(168, 86, 10, 10),function()end)
            panelLineBg:setContentSize(CCSizeMake(cellWidth-50,cellHeight))
            panelLineBg:setPosition(cellWidth/2,cellHeight/2)
            cell:addChild(panelLineBg)

            if self.fleetSlotVo and self.fleetSlotVo.troops then
                for k=1,6 do
                    local posX=cellWidth-math.ceil(k/3)*280
                    local posY=cellHeight-(((k-1)%3)*220)-40

                    local bgSp =LuaCCScale9Sprite:createWithSpriteFrameName("BgEmptyTank.png",CCRect(10, 10, 20, 20),function()end)
                    bgSp:setContentSize(CCSizeMake(150,150))
                    bgSp:ignoreAnchorPointForPosition(false)
                    bgSp:setAnchorPoint(ccp(0,1))
                    bgSp:setIsSallow(false)
                    bgSp:setTouchPriority(-(self.layerNum-1)*20-2)
                    bgSp:setPosition(ccp(posX,posY))
                    cell:addChild(bgSp,1)
                    
                    local v=self.fleetSlotVo.troops[k]
                    if v[1]~=nil and v[2]>0 then
                        local slotId=tonumber(RemoveFirstChar(v[1]))
                        local icon = CCSprite:createWithSpriteFrameName(tankCfg[slotId].icon)
                        icon:setPosition(getCenterPoint(bgSp))
                        bgSp:addChild(icon,2)

                        local str=(getlocal(tankCfg[slotId].name)).."("..tostring(v[2])..")"
                        local descLable = GetTTFLabelWrap(str,fontSize,CCSizeMake(260,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
                        descLable:setAnchorPoint(ccp(0.5,1))
                        descLable:setPosition(ccp(bgSp:getContentSize().width/2,-10))
                        bgSp:addChild(descLable,2)
                    end
                end
            end
        end
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end

function aDDomainWarSlotInfoDialog:dispose()
    self.contentTv = nil
    self.fleetSlotVo = nil
    self.statusInfo = nil
end
