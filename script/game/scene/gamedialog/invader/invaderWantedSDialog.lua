--入侵军悬赏小面板
invaderWantedSDialog=smallDialog:new()

function invaderWantedSDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    nc.dialogWidth=600
    nc.dialogHeight=640
    nc.totalNum = nil
    nc.tv = nil
    return nc
end

function invaderWantedSDialog:init(layerNum)
    self.isTouch=nil
    self.layerNum=layerNum
    local function nilFunc()
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("invader_info_bg.png",CCRect(210, 150, 1, 1),nilFunc)
    self.bgSize=CCSizeMake(self.dialogWidth,self.dialogHeight)
    dialogBg:setContentSize(self.bgSize)
    dialogBg:setTouchPriority(-(self.layerNum-1)*20-2)

    self.bgLayer=dialogBg

    
    self.dialogLayer=CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer,2)
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()

    local function close()
        if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            PlayEffect(audioCfg.mouseClick)
            return self:close()
        end
    end
    
    local titleLb=GetTTFLabel(getlocal("invader_wanted_title"),26,true)
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight - 32))
    dialogBg:addChild(titleLb,1)

    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(G_VisibleSize)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(touchDialogBg,1)
    
    self.totalNum = invaderVoApi:getWantedNum()
    
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(tvCallBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.dialogWidth - 40,self.dialogHeight-74),nil)--4是上下间隔
    self.tv:setTableViewTouchPriority(-(layerNum-1)*20-4)
    self.tv:setPosition(ccp(20,10))
    dialogBg:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(80)

    self.refreshData.tableView = self.tv

    self:addForbidSp(self.bgLayer,self.bgSize,layerNum)

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(getCenterPoint(sceneGame))
    return self.dialogLayer
end

function invaderWantedSDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return math.ceil(self.totalNum/2)
    elseif fn=="tableCellSizeForIndex" then 
        if G_getCurChoseLanguage()=="es" then
            return  CCSizeMake(self.dialogWidth - 40,460)
        end          
        return  CCSizeMake(self.dialogWidth - 40,440)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellW = self.dialogWidth - 40
        local cellH = 440
        if G_getCurChoseLanguage()=="es" then
            cellH = 460
        end

        local function findInvader(tag,object)
            if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                G_closeAllSmallDialog()
                local wantedData = invaderVoApi:getWantedDataByIndex(tag)
                if wantedData then
                    worldScene:focus(wantedData[1],wantedData[2])
                end
            end
        end

        for i=1,2 do
            local showIndex = idx*2 + i
            if showIndex <= self.totalNum then
                local wantedData = invaderVoApi:getWantedDataByIndex(showIndex)
                if wantedData then
                    local lv,fight,curHp,totalHp = tonumber(wantedData[3]) or 0,tonumber(wantedData[4]) or 0, tonumber(wantedData[5]) or 0,tonumber(wantedData[6]) or 0
                    local name = wantedData[10] or ""
                    local beKilledName
                    local pic = wantedData[7] or playerVoApi:getDefaultPic(1)
                    local picBox = wantedData[8]
                    local picAdd = wantedData[9]
                    local picCfg,picBoxCfg,picAddCfg
                    if pic then
                        picCfg = playerVoApi:getPhotoCfgById(pic)
                    end
                    if picBox then
                        picBoxCfg = playerVoApi:getPhotoCfgById(picBox)
                    end
                    if picAdd then
                        picAddCfg = playerVoApi:getPhotoCfgById(picAdd)
                    end

                    local killed = false
                    if curHp == 0 then
                        killed = true
                        beKilledName = wantedData[11] or ""
                    end

                    local bgSp
                    if killed == true then
                        bgSp = GraySprite:createWithSpriteFrameName("invader_wanted_bg.png")
                    else
                        bgSp=CCSprite:createWithSpriteFrameName("invader_wanted_bg.png")
                    end
                    bgSp:setAnchorPoint(ccp(0.5,1))
                    if i == 1 then
                        bgSp:setPosition(ccp(cellW*0.25,390))
                    else
                        bgSp:setPosition(ccp(cellW*0.75,390))
                    end
                    cell:addChild(bgSp)

                    local titleLb=GetTTFLabel(getlocal("invader_wanted_title"..showIndex),30,true)
                    titleLb:setAnchorPoint(ccp(0.5,0.5))
                    titleLb:setPosition(bgSp:getContentSize().width*0.5,bgSp:getContentSize().height - 62)
                    bgSp:addChild(titleLb)
                    titleLb:setColor(ccc3(38, 35, 32))
                    
                    local nameLb=GetTTFLabel(name,20,true)
                    nameLb:setAnchorPoint(ccp(0.5,0.5))
                    nameLb:setPosition(bgSp:getContentSize().width*0.5,130)
                    bgSp:addChild(nameLb)
                    nameLb:setColor(ccc3(38, 35, 32))

                    local lvLb=GetTTFLabel(getlocal("alliance_info_level")..lv,20,true)
                    lvLb:setAnchorPoint(ccp(0.5,0.5))
                    lvLb:setPosition(bgSp:getContentSize().width*0.5,100)
                    bgSp:addChild(lvLb)
                    lvLb:setColor(ccc3(38, 35, 32))

                    local fightLb=GetTTFLabel(getlocal("alliance_settings_power")..FormatNumber(fight),20,true)
                    fightLb:setAnchorPoint(ccp(0.5,0.5))
                    fightLb:setPosition(bgSp:getContentSize().width*0.5,70)
                    bgSp:addChild(fightLb)
                    fightLb:setColor(ccc3(38, 35, 32))

                    local hpLb=GetTTFLabel(getlocal("tankBlood")..":"..FormatNumber(curHp).."/"..FormatNumber(totalHp),20,true)
                    hpLb:setAnchorPoint(ccp(0.5,0.5))
                    hpLb:setPosition(bgSp:getContentSize().width*0.5,40)
                    bgSp:addChild(hpLb)
                    hpLb:setColor(ccc3(38, 35, 32))
                    
                    local playerPic = playerVoApi:getPlayerPhotoSpGroup(pic,{picBox,picAdd},nil,nil,nil,"playerPhoto_defaultBox.png",killed)
                    playerPic:setAnchorPoint(ccp(0.5,0.5))
                    playerPic:setScale(1.5)
                    playerPic:setPosition(ccp(bgSp:getContentSize().width*0.5,202))
                    bgSp:addChild(playerPic)

                    local pointBase = invaderVoApi:getWantedPoint(showIndex)
                    local getLb=GetTTFLabelWrap(getlocal("invader_wanted_desc",{pointBase}),20,CCSizeMake(bgSp:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
                    getLb:setAnchorPoint(ccp(0.5,0))
                    getLb:setPosition(bgSp:getPositionX(),bgSp:getPositionY() + 2)
                    getLb:setColor(ccc3(106, 106, 106))
                    cell:addChild(getLb)

                    if killed == false then
                        local invaderItem=GetButtonItem("invader_btn.png","invader_btn_down.png","invader_btn_down.png",findInvader,showIndex,getlocal("invader_findWanted"),24)
                        local invaderMenu=CCMenu:createWithItem(invaderItem)
                        invaderMenu:setTouchPriority(-(self.layerNum-1)*20-3)
                        invaderItem:setAnchorPoint(ccp(0.5,0.5))
                        invaderMenu:setPosition(bgSp:getPositionX(),20)
                        cell:addChild(invaderMenu)
                    else
                        local killedBg = CCSprite:createWithSpriteFrameName("invader_wanted_killed_bg.png")
                        killedBg:setAnchorPoint(ccp(0.5,0.5))
                        killedBg:setPosition(bgSp:getContentSize().width/2, bgSp:getContentSize().height/2)
                        bgSp:addChild(killedBg)
                        killedBg:setRotation(-30)

                        local killedLb=GetTTFLabelWrap(getlocal("task_tab3_fb_lab7"),56,CCSizeMake(killedBg:getContentSize().width - 10,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter,"Helvetica-Bold")
                        killedLb:setAnchorPoint(ccp(0.5,0.5))
                        killedLb:setPosition(killedBg:getContentSize().width/2,killedBg:getContentSize().height/2)
                        killedLb:setColor(ccc3(164, 45, 49))
                        killedBg:addChild(killedLb)
                        
                        if beKilledName and beKilledName ~= "" then
                            local beKilledLb=GetTTFLabelWrap(getlocal("invader_wanted_beKilled",{beKilledName}),G_t4,CCSizeMake(bgSp:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                            beKilledLb:setAnchorPoint(ccp(0.5,0.5))
                            beKilledLb:setPosition(bgSp:getPositionX(),20)
                            cell:addChild(beKilledLb)
                        end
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

function invaderWantedSDialog:dispose()
    self.totalNum = nil
    self.dialogWidth=nil
    self.dialogHeight=nil
    self.tv = nil
    self = nil
end
