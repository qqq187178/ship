localWarOfficeDialog=commonDialog:new()
function localWarOfficeDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer=nil
    self.layerNum=nil
    self.cellHeight=1280

    return nc
end

function localWarOfficeDialog:initTableView()
    localWarVoApi:updateOffice()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd=LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW, G_SH-80),nil)
    self.bgLayer:addChild(self.tv)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(0,0))
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setMaxDisToBottomOrTop(120)
end

function localWarOfficeDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(G_SW,self.cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellWidth=G_SW
        local cellHeight=self.cellHeight
        local curPosY=cellHeight

        local allianceName=getlocal("fight_content_null")
        local ownCityInfo=localWarVoApi:getOwnCityInfo()
        if ownCityInfo and ownCityInfo.own_at and base.serverTime<tonumber(ownCityInfo.own_at) and ownCityInfo.name then
            allianceName=ownCityInfo.name
        end

        G_addSp_noPlist(cell, "public/localWarNew/localWarNew_officeBkg.jpg", ccp(0, self.cellHeight), {anchorCcp=ccp(0,1), childNum=0})

        local titleBkg=G_addSp(cell, ccp(G_SW*0.5, curPosY), "localWarNew_officeTitleBkg.png", {anchorCcp=ccp(0.5,1)})
        G_addLb(titleBkg, G_getC(titleBkg), allianceName, 20, {anchorCcp=ccp(0.5,0.5), childNum=3})
        curPosY=curPosY-G_getH(titleBkg)
        
        local function cellClick1(hd,fn,idx)
        end
        local function showKingInfo( ... )
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)

                localWarVoApi:showOfficeInfoDialog(self.layerNum+1,1)
            end
        end
        local kingSpBg=LuaCCSprite:createWithSpriteFrameName("localWarNew_firstBkg.png",showKingInfo)
        kingSpBg:setTouchPriority(-(self.layerNum-1)*20-2)
        kingSpBg:setAnchorPoint(ccp(0.5,1))
        kingSpBg:setPosition(ccp(cellWidth/2,curPosY))
        cell:addChild(kingSpBg)
        local kingSp
        local kingInfo=localWarVoApi:getOfficeByType(1)
        if kingInfo and kingInfo[5] then
            kingSp = playerVoApi:getPhotoContainer(kingInfo[5], kingInfo[6], kingInfo[7])
            kingSp:setScale(135/kingSp:getContentSize().width)
        else
            kingSp=CCSprite:createWithSpriteFrameName("Office1.png")
        end
        kingSp:setPosition(ccp(kingSpBg:getContentSize().width/2,kingSpBg:getContentSize().height/2+20))
        kingSpBg:addChild(kingSp)
        G_addLb(kingSpBg, ccp(G_getW(kingSpBg)*0.5, G_getH(kingSpBg)-25), getlocal("local_war_office_1"), G_getLS(18,16), {anchorCcp=ccp(0.5,0.5), childNum=3, fColor=ccc3(255,240,185)})
        G_addLb(kingSpBg, ccp(G_getW(kingSpBg)*0.5, 55), kingInfo and kingInfo[2] or "", G_getLS(20,18), {anchorCcp=ccp(0.5,0.5)})

        curPosY=curPosY-360
        local titleBkg=G_addSp(cell, ccp(G_SW*0.5, curPosY), "localWarNew_officeTitleBkg2.png", {anchorCcp=ccp(0.5,1)})
        G_addLb(titleBkg, G_getC(titleBkg), getlocal("local_war_help_title8"), 20, {anchorCcp=ccp(0.5,0.5), childNum=3})
        curPosY=curPosY-G_getH(titleBkg)-10

        for i=1,8 do
            local index=i+1
            local function onClickSetOffice()
                if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                    if G_checkClickEnable()==false then
                        do
                            return
                        end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)

                    if localWarVoApi:canSetOffice(index)==true then
                        localWarVoApi:showSetOfficeDialog(self.layerNum+1,index)
                    else
                        localWarVoApi:showOfficeInfoDialog(self.layerNum+1,index)
                    end
                end
            end
            if localWarCfg.jobs and localWarCfg.jobs[index] then
                local officeBg=LuaCCSprite:createWithSpriteFrameName("localWarNew_otherBkg.png",onClickSetOffice)
                officeBg:setTouchPriority(-(self.layerNum-1)*20-2)
                local spaceX=(cellWidth-officeBg:getContentSize().width*4)/4
                local posX=spaceX/2+officeBg:getContentSize().width/2+((i-1)%4)*(spaceX+officeBg:getContentSize().width)
                local spaceY=10
                local firstY=curPosY-spaceY/2-officeBg:getContentSize().height/2
                local posY=firstY-math.floor((i-1)/4)*(spaceY+officeBg:getContentSize().height)
                officeBg:setPosition(ccp(posX,posY))
                cell:addChild(officeBg,1)


                local pic=localWarCfg.jobs[index].pic
                local title=getlocal(localWarCfg.jobs[index].title)
                local playerInfo=localWarVoApi:getOfficeByType(index)
                local playerName
                if playerInfo and playerInfo[2] then
                    playerName=playerInfo[2]
                end
                if pic and title then
                    local officeSp
                    if playerInfo and playerInfo[5] then
                        officeSp=playerVoApi:getPlayerPhotoSpById(playerInfo[5])
                    else
                        officeSp=CCSprite:createWithSpriteFrameName(pic)
                    end
                    officeSp:setScale(100/officeSp:getContentSize().width)
                    officeSp:setPosition(ccp(officeBg:getContentSize().width/2+5,officeBg:getContentSize().height-65))
                    -- officeSp:setScale(scale)
                    officeBg:addChild(officeSp)
                    -- local titleLb=GetTTFLabel(title,16)

                    local titleLb =GetTTFLabelWrap(title,G_getLS(16,16),CCSizeMake(130, 0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                    titleLb:setAnchorPoint(ccp(0.5,0.5))
                    titleLb:setPosition(ccp(officeBg:getContentSize().width/2,50))
                    officeBg:addChild(titleLb)
                    
                    if playerName and type(playerName)=="string" then
                        local nameLb=GetTTFLabel(playerName,16)
                        nameLb:setAnchorPoint(ccp(0.5,0.5))
                        nameLb:setPosition(ccp(officeBg:getContentSize().width/2,15))
                        officeBg:addChild(nameLb)
                    end
                end

                if i==8 then
                    curPosY=curPosY-officeBg:getContentSize().height*2-spaceY*2
                end
            end
        end

        curPosY = curPosY - 10
        local titleBkg=G_addSp(cell, ccp(G_SW*0.5, curPosY), "localWarNew_officeTitleBkg2.png", {anchorCcp=ccp(0.5,1)})
        G_addLb(titleBkg, G_getC(titleBkg), getlocal("local_war_office_slave"), 20, {anchorCcp=ccp(0.5,0.5), childNum=3})
        curPosY=curPosY-G_getH(titleBkg)-10

        local slaveType=10
        if localWarCfg.jobs and localWarCfg.jobs[slaveType] then
            local slaveNum=localWarCfg.jobs[slaveType].count
            for i=1,slaveNum do
                -- local playerInfoTab=localWarVoApi:getOfficeByType(slaveType,i)
                local function onClickSetSlave()
                    if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                        if G_checkClickEnable()==false then
                            do
                                return
                            end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        PlayEffect(audioCfg.mouseClick)

                        if localWarVoApi:canSetOffice(slaveType,i)==true then
                            localWarVoApi:showSetOfficeDialog(self.layerNum+1,slaveType,i)
                        else
                            localWarVoApi:showOfficeInfoDialog(self.layerNum+1,slaveType,i)
                        end
                    end
                end

                local slaveBg=LuaCCSprite:createWithSpriteFrameName("localWarNew_otherBkg.png",onClickSetSlave)
                slaveBg:setTouchPriority(-(self.layerNum-1)*20-2)
                local spaceX=(cellWidth-slaveBg:getContentSize().width*4)/4
                local posX=spaceX/2+slaveBg:getContentSize().width/2+((i-1)%4)*(spaceX+slaveBg:getContentSize().width)
                local spaceY=10
                local firstY=curPosY-spaceY/2-slaveBg:getContentSize().height/2
                local posY=firstY-math.floor((i-1)/4)*(spaceY+slaveBg:getContentSize().height)
                slaveBg:setPosition(ccp(posX,posY))
                cell:addChild(slaveBg,1)

                local pic="Office"..slaveType..".png"
                local title=getlocal("local_war_office_"..slaveType)
                local playerInfo=localWarVoApi:getOfficeByType(10,i)
                local playerName
                if playerInfo and playerInfo[2] then
                    playerName=playerInfo[2]
                end
                -- local scale=1
                -- if playerName and type(playerName)=="string" then
                --     if playerInfo[5] then
                --         -- pic="photo"..playerInfo[5]..".png"
                --         scale=1.3
                --     end
                -- end
                if pic and title then
                    local slaveSp
                    if playerInfo and playerInfo[5] then
                        slaveSp=playerVoApi:getPlayerPhotoSpById(playerInfo[5])
                        -- local scale=slaveSp:getScale()
                        -- slaveSp:setScale(scale*1.3)
                    else
                        slaveSp=CCSprite:createWithSpriteFrameName(pic)
                    end
                    slaveSp:setScale(100/slaveSp:getContentSize().width)
                    slaveSp:setPosition(ccp(slaveBg:getContentSize().width/2+5,slaveBg:getContentSize().height-65))
                    -- slaveSp:setScale(scale)
                    slaveBg:addChild(slaveSp)
                    local titleLb=GetTTFLabel(title,16)
                    titleLb:setAnchorPoint(ccp(0.5,0.5))
                    titleLb:setPosition(ccp(slaveBg:getContentSize().width/2,50))
                    slaveBg:addChild(titleLb)
                end

                if playerName and type(playerName)=="string" then
                    local nameLb=GetTTFLabel(playerName,16)
                    nameLb:setAnchorPoint(ccp(0.5,0.5))
                    nameLb:setPosition(ccp(slaveBg:getContentSize().width/2,30))
                    slaveBg:addChild(nameLb)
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

function localWarOfficeDialog:refresh()

end

function localWarOfficeDialog:tick()
    localWarVoApi:updateOffice()
    if self and self.tv and localWarVoApi:getOfficeFlag()==0 then
        localWarVoApi:setOfficeFlag(1)
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function localWarOfficeDialog:dispose()
    self.bgLayer=nil
    self.layerNum=nil
end
