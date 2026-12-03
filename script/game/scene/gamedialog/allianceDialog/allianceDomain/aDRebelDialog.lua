--公海领地捕获海盗排行界面
aDRebelDialog=commonDialog:new()

function aDRebelDialog:new(rebelList,hadReward)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.rebelList = rebelList --海盗捕获列表
    self.hadReward = hadReward -- 是否已经领取过奖励
    self.showBg = nil
    self.showTb = {}
    self.myRank = nil
    self.refreshTime = nil--界面刷新时间
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/allianceDomain/allianceDomainImage2.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/allianceDomain/allianceDomainMiniMap.plist")
    return nc
end

--判断我的军团是否上榜
function aDRebelDialog:checkIfOnRank(selfId)
    if self.rebelList then
        for k,v in pairs(self.rebelList) do
            if v and tonumber(v[2]) == tonumber(selfId) then
                do return v[1] end
            end
        end
    end
    return nil
end

--设置对话框里的tableView
function aDRebelDialog:initTableView()
    self.titleLabel:setColor(G_ColorBuildTitle)
    local fontSize = 20
    local cellW = G_VisibleSizeWidth-40
    local posY = G_VisibleSizeHeight-80

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    self.showBg=CCSprite:create("public/allianceDomain/aD_rebelBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    self.showBg:setAnchorPoint(ccp(0.5,1))
    self.showBg:setPosition(G_VisibleSizeWidth/2,posY)
    self.bgLayer:addChild(self.showBg)


    local function showInfo()
        PlayEffect(audioCfg.mouseClick) 
        local tabStr={"\n",
        getlocal("allianceDomain_rebel_info4"),"\n",
        getlocal("allianceDomain_rebel_info3"),"\n",
        getlocal("allianceDomain_rebel_info2"),"\n",
        getlocal("allianceDomain_rebel_info1"),"\n",
        "\n"}
        local tabColor={}--{nil,G_ColorYellowPro,nil}
        local td=smallDialog:new()
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,22,tabColor,nil,nil,true)
        sceneGame:addChild(dialog,self.layerNum+1) 
    end
    local infoItem = GetButtonItem("aD_infoBtn.png","aD_infoBtnDown.png","aD_infoBtnDown.png",showInfo,11,nil,nil)
    local infoBtn = CCMenu:createWithItem(infoItem)
    infoBtn:setPosition(ccp(G_VisibleSizeWidth - 50,posY - 50))
    infoBtn:setTouchPriority(-(self.layerNum-1)*20-3)
    self.bgLayer:addChild(infoBtn)
    
    local selfAlliance=allianceVoApi:getSelfAlliance()
    local rank = self:checkIfOnRank(selfAlliance.aid)
    local rankStr = rank
    if rank == nil then
        rankStr = getlocal("dimensionalWar_out_of_rank")
    end

    self.myRank = GetTTFLabel(getlocal("allianceDomain_main_rebel_my",{selfAlliance.name}).."("..rankStr..")",fontSize)
    self.myRank:setAnchorPoint(ccp(0.5,0.5))
    self.myRank:setPosition(ccp(G_VisibleSizeWidth/2,posY - 25))
    self.bgLayer:addChild(self.myRank)

    local isRewardTime,refreshTime = allianceDomainVoApi:checkIfRebelRewardTime()
    self.refreshTime = refreshTime
    if rank and isRewardTime == true then
        local rewardTb
        local personRTb = allianceDomainVoApi:getRebelRewardPersonByRank(rank)
        if allianceDomainVoApi:checkIsLeader() == true then
            rewardTb = allianceDomainVoApi:getRebelRewardByRank(rank)
            if personRTb then
                local startIndex = SizeOfTable(rewardTb) + 1
                for k,v in pairs(personRTb) do
                    v.index = startIndex
                    table.insert(rewardTb,v)
                    startIndex = startIndex + 1
                end
            end
        else
            rewardTb = personRTb
        end
        if rewardTb then
            local oneW = 100
            local iconSize = oneW-10
            local startX = G_VisibleSizeWidth/2 - (SizeOfTable(rewardTb) * oneW)/2
            local rIndex = 1
            for k,v in pairs(rewardTb) do
                local icon=G_getItemIcon(v,iconSize,true,self.layerNum+1)
                icon:setPosition(startX + oneW/2 + oneW * (rIndex - 1),190)
                self.showBg:addChild(icon)
                table.insert(self.showTb,icon)
                icon:setTouchPriority(-(self.layerNum-1)*20-4)

                local numLb=GetTTFLabel("x"..FormatNumber(v.num),20)
                numLb:setAnchorPoint(ccp(1,0))
                numLb:setPosition(ccp(icon:getPositionX()+iconSize/2,icon:getPositionY()-iconSize/2))
                self.showBg:addChild(numLb)
                table.insert(self.showTb,numLb)
                rIndex = rIndex + 1
            end
        end

        --领奖按钮
        local function onClickReward()
            PlayEffect(audioCfg.mouseClick)
            self:getReward() 
        end
        local rewardStr = getlocal("newGiftsReward")
        if self.hadReward == true then
            rewardStr = getlocal("activity_hadReward")
        end
        local rewardItem=GetButtonItem("BigBtnBlue.png","BigBtnBlue_Down.png","BigBtnBlue_Down.png",onClickReward,nil,rewardStr,fontSize)
        local rewardBtn=CCMenu:createWithItem(rewardItem)
        rewardBtn:setPosition(ccp(G_VisibleSizeWidth/2,90))
        rewardBtn:setTouchPriority(-(self.layerNum-1)*20-4)
        self.showBg:addChild(rewardBtn)
        table.insert(self.showTb,rewardBtn)
        if self.hadReward == true then
            rewardItem:setEnabled(false)
        end
    end

    posY = posY - self.showBg:getContentSize().height
    local tipStr = getlocal("allianceDomain_main_rebel_tip1",{10})
    if isRewardTime == true then
        tipStr = getlocal("allianceDomain_main_rebel_tip2",{22})
    end
    self.tipLb = GetTTFLabelWrap(tipStr,fontSize,CCSizeMake(G_VisibleSizeWidth-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    self.tipLb:setAnchorPoint(ccp(0.5,0))
    self.tipLb:setPosition(ccp(G_VisibleSizeWidth/2, posY + 20))
    self.bgLayer:addChild(self.tipLb)

    local function nilFunc( ... )
        -- body
    end
    local tvBg = LuaCCScale9Sprite:createWithSpriteFrameName("adCommonBg.png",CCRect(318, 2, 2, 1),nilFunc)
    tvBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,posY - self.bottomBg:getContentSize().height + 5))
    tvBg:setAnchorPoint(ccp(0.5,0))
    tvBg:setPosition(ccp(G_VisibleSizeWidth/2,self.bottomBg:getContentSize().height))
    self.bgLayer:addChild(tvBg)

    local line = CCSprite:createWithSpriteFrameName("aD_line2.png")
    if line then
        line:setAnchorPoint(ccp(0.5,0))
        line:setPosition(ccp(G_VisibleSizeWidth/2,posY))
        self.bgLayer:addChild(line)
    end

    cellW = G_VisibleSizeWidth-200--奖励项占200
    posY = posY - 20
    local w = cellW / 3
    local function getX(index)
        return w * index+ w/2
    end
    local rankLabel=GetTTFLabel(getlocal("rank"),fontSize)
    rankLabel:setAnchorPoint(ccp(0.5,0.5))
    rankLabel:setPosition(getX(0),posY)
    self.bgLayer:addChild(rankLabel)
    rankLabel:setColor(ccc3(101,227,254))
      
    local nameLabel=GetTTFLabel(getlocal("alliance_list_scene_alliance_name"),fontSize)
    nameLabel:setAnchorPoint(ccp(0.5,0.5))
    nameLabel:setPosition(getX(1),posY)
    self.bgLayer:addChild(nameLabel)
    nameLabel:setColor(ccc3(101,227,254))
    
    local killNumLabel=GetTTFLabel(getlocal("allianceDomain_main_killNum"),fontSize)
    killNumLabel:setAnchorPoint(ccp(0.5,0.5))
    killNumLabel:setPosition(getX(2),posY)
    self.bgLayer:addChild(killNumLabel)
    killNumLabel:setColor(ccc3(101,227,254))

    local rewardLabel=GetTTFLabel(getlocal("award"),fontSize)
    rewardLabel:setAnchorPoint(ccp(0.5,0.5))
    rewardLabel:setPosition(G_VisibleSizeWidth-100,posY)
    self.bgLayer:addChild(rewardLabel)
    rewardLabel:setColor(ccc3(101,227,254))

    posY = posY-20
    
    local tvline = CCSprite:createWithSpriteFrameName("aD_line.png")
    if tvline then
        tvline:setScaleX((G_VisibleSizeWidth-20)/tvline:getContentSize().width)
        tvline:setAnchorPoint(ccp(0.5,0))
        tvline:setPosition(ccp(G_VisibleSizeWidth/2,posY))
        self.bgLayer:addChild(tvline)
    end

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,posY - 120),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,120))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)

    self.noRebelList = GetTTFLabelWrap(getlocal("alliance_info_content"),fontSize,CCSizeMake(G_VisibleSizeWidth-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.noRebelList:setAnchorPoint(ccp(0.5,0.5))
    self.noRebelList:setPosition(ccp(G_VisibleSizeWidth/2, 120 + (posY  - 120)/2))
    self.bgLayer:addChild(self.noRebelList)
    if self.rebelList and SizeOfTable(self.rebelList) > 0 then
        self.noRebelList:setVisible(false)
    end
end


function aDRebelDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return SizeOfTable(self.rebelList)
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(G_VisibleSizeWidth,80)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local cellH = 80

    local tvline = CCSprite:createWithSpriteFrameName("aD_line.png")
    if tvline then
        tvline:setAnchorPoint(ccp(0.5,0))
        tvline:setScaleX((G_VisibleSizeWidth-20)/tvline:getContentSize().width)
        tvline:setPosition(ccp(G_VisibleSizeWidth/2,0))
        cell:addChild(tvline)
    end

    local rebelData = self.rebelList[idx + 1]
    local rank = rebelData[1]
    local fontSize = 20
    local w = (G_VisibleSizeWidth-200) / 3
    local function getX(index)
        return w * index+ w/2
    end
    local rankLabel=GetTTFLabel(rank,fontSize)
    rankLabel:setAnchorPoint(ccp(0.5,0.5))
    rankLabel:setPosition(getX(0),cellH/2)
    cell:addChild(rankLabel)
    rankLabel:setColor(ccc3(211,211,211))
      
    local nameLabel=GetTTFLabel(rebelData[3],fontSize)
    nameLabel:setAnchorPoint(ccp(0.5,0.5))
    nameLabel:setPosition(getX(1),cellH/2)
    cell:addChild(nameLabel)
    nameLabel:setColor(ccc3(211,211,211))
    
    local killLabel=GetTTFLabel(rebelData[4],fontSize)
    killLabel:setAnchorPoint(ccp(0.5,0.5))
    killLabel:setPosition(getX(2),cellH/2)
    cell:addChild(killLabel)
    killLabel:setColor(ccc3(211,211,211))

    local rewardTb = allianceDomainVoApi:getRebelRewardByRank(rank)
    local personRTb = allianceDomainVoApi:getRebelRewardPersonByRank(rank)
    if personRTb then
        local startIndex = SizeOfTable(rewardTb) + 1
        for k,v in pairs(personRTb) do
            v.index = startIndex
            table.insert(rewardTb,v)
            startIndex = startIndex + 1
        end
    end
    if rewardTb then
        local function showInfo()
            if self.tv and self.tv:getIsScrolled() == true then
                return false
            end
            return true
        end
        local iconW = 62
        local iconSize = iconW-2
        local totalW = SizeOfTable(rewardTb) * iconW
        local startX = (G_VisibleSizeWidth-100) - totalW/2
        local rIndex = 1
        for k,v in pairs(rewardTb) do
            local icon=G_getItemIcon(v,iconSize,true,self.layerNum+1,showInfo)
            icon:setPosition(startX + iconW/2 + iconW * (rIndex - 1),cellH/2)
            cell:addChild(icon)
            icon:setTouchPriority(-(self.layerNum-1)*20-2)

            local numLb=GetTTFLabel("x"..FormatNumber(v.num),16)
            numLb:setAnchorPoint(ccp(1,0))
            numLb:setPosition(ccp(icon:getPositionX()+iconSize/2,icon:getPositionY()-iconSize/2))
            cell:addChild(numLb)

            rIndex = rIndex + 1
        end
    end
    return cell
  elseif fn=="ccTouchBegan" then
    return true
  elseif fn=="ccTouchMoved" then
  elseif fn=="ccTouchEnded"  then
  end
end

function aDRebelDialog:doUserHandler()
    self.bottomBg = CCSprite:createWithSpriteFrameName("adBottomBg.png")
    if self.bottomBg==nil then
        self.bottomBg = CCSprite:createWithSpriteFrameName("BlackBg.png")
    end
    self.bottomBg:setAnchorPoint(ccp(0.5,0))
    self.bottomBg:setPosition(ccp(G_VisibleSizeWidth/2,0))
    self.bgLayer:addChild(self.bottomBg)

    local fontSize = 25
    local btnMenu = CCMenu:create()
    --个人排名
    local function onClickRank()
        PlayEffect(audioCfg.mouseClick)
        allianceDomainVoApi:showRebelPersonDialog(self.layerNum + 1)
    end
    local rankItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onClickRank,1,getlocal("allianceDomain_main_rebel_personRank"),fontSize)
    btnMenu:addChild(rankItem)

    local function onClickGo()
        PlayEffect(audioCfg.mouseClick)
        G_closeAllCommonDialog()
        if mainUI then
            mainUI:changeToWorld()
        end
    end
    local goItem=GetButtonItem("BigBtnGreen.png","BigBtnGreen_Down.png","BigBtnGreen_Down.png",onClickGo,2,getlocal("allianceDomain_main_rebel_goto"),fontSize)
    btnMenu:addChild(goItem)
   

    -- local function onClickReturn()
    --     PlayEffect(audioCfg.mouseClick)
    --     self:close()
    -- end
    -- local returnItem=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",onClickReturn,3,getlocal("coverFleetBack"),fontSize)
    -- btnMenu:addChild(returnItem)

    btnMenu:alignItemsHorizontallyWithPadding(60)
    btnMenu:setPosition(ccp(G_VisibleSizeWidth/2,self.bottomBg:getContentSize().height/2))
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(btnMenu)
end

function aDRebelDialog:getReward()
    if self.hadReward == true then
        do return end
    end

    local isRewardTime,refreshTime = allianceDomainVoApi:checkIfRebelRewardTime()
    if isRewardTime == true then
        local function onRequestEnd(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                self.hadReward = true
                self:refresh()
                local rank = sData.data.rank
                local commander = sData.data.commander
                local rewardTb = allianceDomainVoApi:getRebelRewardPersonByRank(rank)
                if commander == true then
                    local rewardTb2 = allianceDomainVoApi:getRebelRewardByRank(rank)
                    local startIndex = SizeOfTable(rewardTb) + 1
                    for k,v in pairs(rewardTb2) do
                        v.index = startIndex
                        table.insert(rewardTb,v)
                        startIndex = startIndex + 1
                    end
                end
                for k,v in pairs(rewardTb) do
                    if type=="ad" then
                        if key=="r6" then
                            self:addUranium(v.num)
                        elseif key=="r7" then
                            self:addNaturalGas(v.num)
                        elseif key=="g1" then
                            self:addMoney(v.num)
                        end
                    else
                        G_addPlayerAward(v.type,v.key,v.id,v.num,nil,true)
                    end
                end
                G_showRewardTip(rewardTb)
                print("~~~~~~~~~~领取捕获海盗奖励成功！！！~~~~~~~~~~")
            end
        end
        socketHelper:allianceDomainRebelRewardGet(onRequestEnd)
    end
end

function aDRebelDialog:tick()
    if self.refreshTime and base.serverTime >= self.refreshTime then
        local function refresh(rebelList,hadReward)
            self.rebelList = rebelList --海盗捕获列表
            self.hadReward = hadReward
            self:refresh()
            if self.tv then
                self.tv:reloadData()
            end
        end
        allianceDomainVoApi:getRebelList(refresh)
    end
end

function aDRebelDialog:refresh()
    local isRewardTime,refreshTime = allianceDomainVoApi:checkIfRebelRewardTime()
    self.refreshTime = refreshTime

    if self.tipLb then
        local tipStr = getlocal("allianceDomain_main_rebel_tip1")
        if isRewardTime == true then
            tipStr = getlocal("allianceDomain_main_rebel_tip2")
        end
        self.tipLb:setString(tipStr)
    end
    local selfAlliance=allianceVoApi:getSelfAlliance()
    local rank = self:checkIfOnRank(selfAlliance.aid)
    if self.myRank then
        local rankStr = rank
        if rank == nil then
            rankStr = getlocal("dimensionalWar_out_of_rank")
        end
        self.myRank:setString(getlocal("allianceDomain_main_rebel_my",{selfAlliance.name}).."("..rankStr..")")
    end
    
    if self.showBg then
        if self.showTb then
            for k,v in pairs(self.showTb) do
                v:removeFromParentAndCleanup(true)
            end
            self.showTb = nil
        end
        self.showTb = {}
        if rank and isRewardTime == true then
            local rewardTb
            local personRTb = allianceDomainVoApi:getRebelRewardPersonByRank(rank)
            if allianceDomainVoApi:checkIsLeader() == true then
                rewardTb = allianceDomainVoApi:getRebelRewardByRank(rank)
                if personRTb then
                    local startIndex = SizeOfTable(rewardTb) + 1
                    for k,v in pairs(personRTb) do
                        v.index = startIndex
                        table.insert(rewardTb,v)
                        startIndex = startIndex + 1
                    end
                end
            else
                rewardTb = personRTb
            end
            if rewardTb then
                local oneW = 100
                local iconSize = oneW-10
                local startX = G_VisibleSizeWidth/2 - (SizeOfTable(rewardTb) * oneW)/2
                local rIndex = 1
                for k,v in pairs(rewardTb) do
                    local icon=G_getItemIcon(v,iconSize,true,self.layerNum+1)
                    icon:setPosition(startX + oneW/2 + oneW * (rIndex - 1),190)
                    self.showBg:addChild(icon)
                    table.insert(self.showTb,icon)
                    icon:setTouchPriority(-(self.layerNum-1)*20-4)

                    local numLb=GetTTFLabel("x"..FormatNumber(v.num),20)
                    numLb:setAnchorPoint(ccp(1,0))
                    numLb:setPosition(ccp(icon:getPositionX()+iconSize/2,icon:getPositionY()-iconSize/2))
                    self.showBg:addChild(numLb)
                    table.insert(self.showTb,numLb)

                    rIndex = rIndex + 1
                end
            end

            --领奖按钮
            local function onClickReward()
                PlayEffect(audioCfg.mouseClick)
                self:getReward() 
            end
            local rewardStr = getlocal("newGiftsReward")
            if self.hadReward == true then
                rewardStr = getlocal("activity_hadReward")
            end
            local rewardItem=GetButtonItem("BigBtnBlue.png","BigBtnBlue_Down.png","BigBtnBlue_Down.png",onClickReward,nil,rewardStr,20)
            local rewardBtn=CCMenu:createWithItem(rewardItem)
            rewardBtn:setPosition(ccp(G_VisibleSizeWidth/2,90))
            rewardBtn:setTouchPriority(-(self.layerNum-1)*20-4)
            self.showBg:addChild(rewardBtn)
            table.insert(self.showTb,rewardBtn)
            if self.hadReward == true then
                rewardItem:setEnabled(false)
            end
        end
    end
end

function aDRebelDialog:dispose()
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/allianceDomain/aD_rebelBg.jpg")
    self.rebelList = nil --海盗捕获列表
    self.hadReward = nil -- 是否已经领取过奖励
    self.showBg = nil
    self.showTb = nil
    self.myRank = nil
    self.refreshTime = nil--界面刷新时间
end




