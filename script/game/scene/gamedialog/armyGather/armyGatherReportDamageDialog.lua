
-- 军团集结 战报中其他人的战损信息
armyGatherReportDamageDialog=commonDialog:new()

function armyGatherReportDamageDialog:new(damageList)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.damageList = damageList

    G_ap("public/armyGather/armyGatherImage")
    return nc
end

function armyGatherReportDamageDialog:initTableView()

    self.panelLineBg:setVisible(false)

    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    end

    self.cellWidth = G_VisibleSizeWidth
    self.cellHeight = 125
    self.tvNum = SizeOfTable(self.damageList)
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd=LuaEventHandler:createHandler(tvCallBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth,G_VisibleSizeHeight-120),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(ccp(0,25))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(80)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function armyGatherReportDamageDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth,self.cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local posX = 15
        local headWidth = 80
        local index = idx+1
        if self.damageList[index] == nil then
            do return cell end
        end
        local userVo = self.damageList[index].u
        local troopData = self.damageList[index].t

        local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("armyGather_black.png", CCRect(14, 14, 2, 2),function()end)
        backSprie:setContentSize(CCSizeMake(self.cellWidth-10,self.cellHeight-5))
        backSprie:setAnchorPoint(ccp(0.5,0.5))
        backSprie:setIsSallow(false)
        backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
        backSprie:setPosition(self.cellWidth/2,self.cellHeight/2)
        cell:addChild(backSprie)

        local bgWidth = backSprie:getContentSize().width
        local bgHeight = backSprie:getContentSize().height
        
        if userVo then

            local userName = userVo[1]
            local userHeadPic = userVo[2]
            local userHeadBorder = userVo[3]
            local userHeadAdd = userVo[4]

            local params = {}
            params.posX = posX
            params.posY = bgHeight-5
            params.headWidth = headWidth
            params.parent = backSprie
            params.pic = userHeadPic
            params.border = userHeadBorder
            params.add = userHeadAdd
            unionDrillVoApi:addPhoto(params)
            
            local nameLb = GetTTFLabelWrap(userName,G_getLS(20,16),CCSizeMake(120,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            nameLb:setAnchorPoint(ccp(0.5,1))
            nameLb:setPosition(posX+headWidth/2,params.posY-headWidth-5)
            nameLb:setColor(G_ColorEquipGreen)
            backSprie:addChild(nameLb)

            local oneRowNum = 6
            local iconWidth = 70
            local numWidth = 10
            local posXTb = G_getIconSequencePosx(1, (iconWidth+numWidth+5), posX+headWidth+25, oneRowNum)
            local posY = bgHeight/2 + 10
            for k = 1, 6, 1 do
                local v = troopData[k]
                if v and string.find(v,"-") ~= nil then
                    local strTb = Split(v,"-")
                    local mHid = tonumber(RemoveFirstChar(strTb[1]))
                    local mTotal = tonumber(strTb[2])
                    local mLost = tonumber(strTb[3]) - mTotal
                    local myIcon = tankVoApi:getFleetPicSp(mHid,nil,4)
                    if myIcon then
                        myIcon:setScale(iconWidth/myIcon:getContentSize().width)
                        myIcon:setAnchorPoint(ccp(0,0.5))
                        myIcon:setPosition(posXTb[k],posY)
                        backSprie:addChild(myIcon,2)

                        local totalLb = GetTTFLabel(mTotal,18)
                        totalLb:setAnchorPoint(ccp(0.5,1))
                        totalLb:setPosition(posXTb[k]+iconWidth/2,posY - iconWidth/2 - 5)
                        backSprie:addChild(totalLb,3)

                        local lostLb = GetTTFLabel(mLost,18)
                        local lostBg = LuaCCScale9Sprite:createWithSpriteFrameName("report_numBg.png",CCRect(3,3,1,1),function()end)
                        lostBg:setContentSize(CCSizeMake(lostLb:getContentSize().width + 8,lostLb:getContentSize().height + 8))
                        lostBg:setAnchorPoint(ccp(1,0))
                        lostBg:setPosition(myIcon:getPositionX()+myIcon:getContentSize().width*myIcon:getScale(),myIcon:getPositionY()-myIcon:getContentSize().height*myIcon:getScale()/2)
                        backSprie:addChild(lostBg,4)

                        lostBg:addChild(lostLb)
                        lostLb:setPosition(getCenterPoint(lostBg))
                        lostLb:setColor(G_ColorRed)
                    end
                else
                    local emptyIcon = CCSprite:createWithSpriteFrameName("BgEmptyTank.png")
                    if emptyIcon then
                        emptyIcon:setScale(iconWidth/emptyIcon:getContentSize().width)
                        emptyIcon:setAnchorPoint(ccp(0,0.5))
                        emptyIcon:setPosition(posXTb[k],posY)
                        backSprie:addChild(emptyIcon,2)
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

function armyGatherReportDamageDialog:showCompleted()
    G_hideAllCommonDialog(self)
end

function armyGatherReportDamageDialog:dispose()

    G_displayAllCommonDialog()

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

    G_rp("public/armyGather/armyGatherImage")
end
