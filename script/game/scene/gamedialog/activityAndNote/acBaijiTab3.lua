acBaijiTab3=commonDialog:new()

function acBaijiTab3:new()
	local nc={}
    setmetatable(nc, self)
	self.__index=self
    self.bgLayer = nil
    self.layerNum = nil
    self.rewardItem = nil
    self.tv = nil
    self.noRankDataLb = nil
	return nc
end	

function acBaijiTab3:init(layerNum)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum

    local fontSize = G_getLS(24,16)
    local rankTip = GetTTFLabelWrap(getlocal("activity_baiji_tab3_rankTip",{acBaijiVoApi:getRankMax(),acBaijiVoApi:getRankMaxShowNum()}),fontSize-2,CCSizeMake(G_VisibleSizeWidth-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    rankTip:setAnchorPoint(ccp(0.5,0.5))
    rankTip:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-340))
    self.bgLayer:addChild(rankTip)
    rankTip:setColor(G_ColorRed)

    local downBg = LuaCCScale9Sprite:createWithSpriteFrameName("acAnni_commonBg.png",CCRect(24,24,54,4),function()end)
    downBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,120))
    downBg:setAnchorPoint(ccp(0.5,0))
    downBg:setPosition(ccp(G_VisibleSizeWidth/2,30))
    self.bgLayer:addChild(downBg)

    local btnStr
    if acBaijiVoApi:isHadRankReward() == true then--已领取奖励
        btnStr = getlocal("activity_hadReward")
    else
        btnStr = getlocal("daily_scene_get")
    end

    local function rewardHandler()
        if G_checkClickEnable()==false then
          do return end
        else
          base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function updateAfterGetReward()
            self:updateRewardItem()
        end
        acBaijiVoApi:doGetRankReward(updateAfterGetReward)
    end
    self.rewardItem=GetButtonItem("ac_germancard_btn1.png","ac_germancard_btn11.png","ac_germancard_btn11.png",rewardHandler,2,btnStr,G_t8,11)
    local rewardMenu=CCMenu:createWithItem(self.rewardItem)
    rewardMenu:setPosition(ccp(downBg:getContentSize().width - 90,downBg:getContentSize().height/2))
    rewardMenu:setTouchPriority(-(self.layerNum-1)*20-3)
    downBg:addChild(rewardMenu)

    if acBaijiVoApi:checkIfCanGetRankReward() == false then
        self.rewardItem:setEnabled(false)
    end
    

    local tipSpace = downBg:getContentSize().width - 180
    local tipStr=getlocal("activity_baiji_tab3_rewardTip")
    local acVo=acBaijiVoApi:getAcVo()
    if(acVo.version==2)then
      tipStr=getlocal("activity_baiji_tab3_rewardTip_v2")
    end
    local rewardTip = GetTTFLabelWrap(tipStr,fontSize,CCSizeMake(tipSpace,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    rewardTip:setAnchorPoint(ccp(0,0.5))
    rewardTip:setPosition(ccp(10,downBg:getContentSize().height/2))
    downBg:addChild(rewardTip)
    rewardTip:setColor(G_ColorYellow2)



    local userRank,userRankData = acBaijiVoApi:getUserRank()
    local userRankStr,userRankStrColor
    if userRank == nil then
        userRankStr = getlocal("dimensionalWar_out_of_rank")
        userRankStrColor = G_ColorGray
    else
        userRankStr = tostring(userRank)
    end

    local bgSp =CCSprite:createWithSpriteFrameName("newRankSelfItemBg.png")
    bgSp:setAnchorPoint(ccp(0.5,1))
    bgSp:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-360))
    self.bgLayer:addChild(bgSp)

    local pointLb = GetTTFLabelWrap(getlocal("activity_baiji_item2",{acBaijiVoApi:getPointCount()}),fontSize,CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    pointLb:setAnchorPoint(ccp(0.5,0.5))
    pointLb:setPosition(ccp(bgSp:getContentSize().width/2,bgSp:getContentSize().height/2))
    bgSp:addChild(pointLb)
    pointLb:setColor(G_ownedColor)

    local userNameLb = GetTTFLabelWrap(playerVoApi:getPlayerName(),fontSize,CCSizeMake(bgSp:getContentSize().width/2-120,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    userNameLb:setAnchorPoint(ccp(0,0.5))
    userNameLb:setPosition(ccp(20,bgSp:getContentSize().height/2))
    bgSp:addChild(userNameLb)

    
    local rankLb = GetTTFLabelWrap(userRankStr,fontSize,CCSizeMake(bgSp:getContentSize().width/2-120,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentCenter)
    rankLb:setAnchorPoint(ccp(1,0.5))
    rankLb:setPosition(ccp(bgSp:getContentSize().width-20,bgSp:getContentSize().height/2))
    bgSp:addChild(rankLb)
    if userRankStrColor then
        rankLb:setColor(userRankStrColor)
    end

    self.noRankDataLb = GetTTFLabelWrap(getlocal("email_zanwu"),fontSize,CCSizeMake(self.bgLayer:getContentSize().width/2-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.noRankDataLb:setAnchorPoint(ccp(0.5,0.5))
    self.noRankDataLb:setPosition(ccp(self.bgLayer:getContentSize().width/2,150+(G_VisibleSizeHeight-360 - 70 - 150)/2))
    self.bgLayer:addChild(self.noRankDataLb)
    local rankData = acBaijiVoApi:getRankData()
    if rankData and SizeOfTable(rankData) > 0 then
        self.noRankDataLb:setVisible(false)
    end
    self:initTableView()
    return self.bgLayer
end

function acBaijiTab3:initTableView()
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-60,G_VisibleSizeHeight-360 - 70 - 150),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1) * 20 - 1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(30,150))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)
end

function acBaijiTab3:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    local rankData = acBaijiVoApi:getRankData()
    if rankData then
        return SizeOfTable(rankData)
    end
    return 0
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(G_VisibleSizeWidth - 60,120)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local fontSize = 24
    local function nilFun(...)
    end

    local rankData = acBaijiVoApi:getRankData()
    local rank = idx + 1
    if rankData and rankData[rank] then
        local userNameStr = rankData[rank].nickname -- 玩家名字
        local pointStr = rankData[rank].score --玩家积分
        local zoneid = tonumber(rankData[rank].zoneid)

        local bgSp =LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_item_bg.png",CCRect(25, 25, 5, 5),nilFun)
        bgSp:setContentSize(CCSizeMake(G_VisibleSizeWidth-60, 115))
        bgSp:setAnchorPoint(ccp(0,0))
        bgSp:setPosition(ccp(0,5))
        cell:addChild(bgSp)

        local nameBgStr
        if rank == 1 then
            nameBgStr = "acBaiji_jin.png"
        elseif rank == 2 then
            nameBgStr = "acBaiji_yin.png"
        elseif rank == 3 then
            nameBgStr = "acBaiji_tong.png"
        else
            nameBgStr = "acBaiji_normal.png"
        end
        if nameBgStr then
            local nameBg = CCSprite:createWithSpriteFrameName(nameBgStr)
            nameBg:setAnchorPoint(ccp(0,1))
            nameBg:setPosition(ccp(0,bgSp:getContentSize().height))
            bgSp:addChild(nameBg)
        end

        local rankLb = GetTTFLabel(rank,fontSize)
        rankLb:setAnchorPoint(ccp(0.5,0.5))
        rankLb:setPosition(ccp(20,bgSp:getContentSize().height - 17))
        bgSp:addChild(rankLb)

        local userNameLb = GetTTFLabel(userNameStr,fontSize)
        local userNameWidth = userNameLb:getContentSize().width
        userNameLb:setAnchorPoint(ccp(0,0.5))
        userNameLb:setPosition(ccp(40,bgSp:getContentSize().height - 17))
        bgSp:addChild(userNameLb)

        local serverName = GetServerNameByID(zoneid) or ""
        local serverNameLb = GetTTFLabelWrap("("..serverName..")",fontSize-2,CCSizeMake(240,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        serverNameLb:setAnchorPoint(ccp(0,0.5))
        serverNameLb:setPosition(ccp(userNameLb:getPositionX()+userNameWidth + 10,bgSp:getContentSize().height - 17))
        bgSp:addChild(serverNameLb)
        serverNameLb:setColor(G_ownedColor)


        local pointLb = GetTTFLabelWrap(getlocal("activity_baiji_item2",{pointStr}),fontSize,CCSizeMake(240,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        pointLb:setAnchorPoint(ccp(0,0.5))
        pointLb:setPosition(ccp(40,(bgSp:getContentSize().height - 34)/2))
        bgSp:addChild(pointLb)
        pointLb:setColor(G_subTitleColor)

        
        local rewardCfg = acBaijiVoApi:getRankRewardCfgByRank(rank)
        if rewardCfg then
            local function canShowIconInfo()
              if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                  return true
              end
              return false
            end
            local showAward=FormatItem(rewardCfg,nil,true)
            local len = SizeOfTable(showAward)
            local startX = bgSp:getContentSize().width/2 - 10
            local space = 75--一个奖励图标所占的空间
            for i=1,len do
                local iconSp,iconScale = G_getItemIcon(showAward[i],space-10,true,self.layerNum,canShowIconInfo,nil,nil,nil,nil,true,nil,18,nil,true)
                iconSp:setAnchorPoint(ccp(0,0.5))
                iconSp:setPosition(ccp(startX+(i-1)*space,pointLb:getPositionY()))
                iconSp:setTouchPriority(-(self.layerNum-1)*20-2)
                bgSp:addChild(iconSp,1)

                local numBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(1, 1, 1, 1),function()end)
                numBkg:setContentSize(CCSizeMake(iconSp:getContentSize().width-10,25))
                numBkg:setAnchorPoint(ccp(0,0))
                numBkg:setOpacity(180)
                numBkg:setPosition(5,5)
                iconSp:addChild(numBkg)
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

--跨零点刷新
function acBaijiTab3:update()
    if self and self.bgLayer then
        if self.noRankDataLb then
            local rankData = acBaijiVoApi:getRankData()
            if rankData and SizeOfTable(rankData) > 0 then
                self.noRankDataLb:setVisible(false)
            else
                self.noRankDataLb:setVisible(true)
            end
        end
        if self.tv then
            self.tv:reloadData()
        end
        self:updateRewardItem()
    end
end

function acBaijiTab3:updateRewardItem()
    if self and self.bgLayer and self.rewardItem then
        local itemLb = self.rewardItem:getChildByTag(11)
        if itemLb then
            local rewardLb = tolua.cast(itemLb,"CCLabelTTF")
            if acBaijiVoApi:isHadRankReward() == true then--已领取奖励
                rewardLb:setString(getlocal("activity_hadReward"))
                self.rewardItem:setEnabled(false)
            else
                rewardLb:setString(getlocal("daily_scene_get"))
                if acBaijiVoApi:checkIfCanGetRankReward() == true then--可以领取奖励
                    self.rewardItem:setEnabled(true)
                else--没领取且不可领取奖励
                    self.rewardItem:setEnabled(false)
                end
            end
        end
    end
end


function acBaijiTab3:dispose()
    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer=nil
    self.layerNum = nil
    self.tv = nil
    self.noRankDataLb = nil
    self = nil
end
