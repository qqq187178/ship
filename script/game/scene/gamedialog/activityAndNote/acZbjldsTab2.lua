-- 配件精炼 排行榜页签
acZbjldsTab2 ={}
function acZbjldsTab2:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    G_ap("public/acBbw/acBbwImages2021")
    G_ap("boatImage/newUI2/newUI_build")
    return nc
end

function acZbjldsTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acZbjldsTab2:initTableView()
    local cb = function()
        self:initTitle() 
    end
    acZbjldsVoApi:ranklist(cb)
end

function acZbjldsTab2:initTitle()

    self.rankList, ret, status, acStage = acZbjldsVoApi:getRankData()

    local rewardItem
    local function rewardHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if acStage == 1 then --活动中 提示
            local tipStr = getlocal("ac_zbjlds_rank_btnTip")
            --飘字
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), 
                CCRect(168, 86, 10, 10),tipStr, 28)
            return
        elseif status == 2 or status == 3 then --没有上榜
            local tipStr = getlocal("ac_zbjlds_rank_no_reward") --无可领取奖励
            --飘字
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), 
                CCRect(168, 86, 10, 10),tipStr, 28)
            return
        elseif status == 5  then
            local tipStr = getlocal("ac_zbjlds_rank_reward_get") --奖励已经领取
            --飘字
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), 
                CCRect(168, 86, 10, 10),tipStr, 28)
            return            
        end
        local function rewardCallBack() 
            if self and tolua.cast(self.bgLayer, "CCLayer") and rewardItem then
                local lb = tolua.cast(rewardItem:getChildByTag(37),"CCLabelTTF")
                if lb then
                    lb:setString(getlocal("activity_hadReward"))
                end
                rewardItem:setEnabled(false)
            end
        end
        --去领奖
        acZbjldsVoApi:rankreward(rewardCallBack)
    end
    rewardItem=GetButtonItem6("newUI_btn2.png",rewardHandler,getlocal("newGiftsReward"),G_getLS(20,16),37)
    rewardItem:setPosition(G_VisibleSizeWidth/2, 45)
    if acStage == 1 then
        rewardItem:setEnabled(false)
    end

    local function showReward()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        acZbjldsVoApi:openRewardShow(self.layerNum+1,self)
    end
    local displayItem=GetButtonItem6("adj_icon_rewardPreview.png",showReward)
    displayItem:setPosition(G_VisibleSizeWidth-75, rewardItem:getPositionY())

    local menuDesc=CCMenu:createWithItem(rewardItem)
    menuDesc:addChild(displayItem)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-6)
    menuDesc:setPosition(0,0)
    self.bgLayer:addChild(menuDesc,5)
    
    self.tvNum = SizeOfTable(self.rankList)
    self.cellH = 115
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local bottomDiffY = 175
    local tvHeight = G_VisibleSizeHeight-470-bottomDiffY
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,tvHeight),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(0,bottomDiffY)
    self.tv:setMaxDisToBottomOrTop(50)
    self.bgLayer:addChild(self.tv)

    local bottomBgSp=G_addScale9Sp(self.bgLayer, ccp(0, 102), "new_build_bkg1.png", CCRect(110, 91, 1, 1), CCSizeMake(G_SW, 182), {anchorCcp=ccp(0,1)} )

    local startPosX = 27/2
    local posXTb = {}
    local strTb = { {getlocal("rank"), startPosX+45}, {getlocal("alliance_scene_button_info_name"), G_VisibleSizeWidth/2}, {getlocal("warAirShip_lb_talentTitle_s106_6"), G_VisibleSizeWidth-startPosX-100} }
    for k,v in pairs(strTb) do
        local subTitleLb=GetTTFLabelWrap(v[1],G_getLS(22,18),CCSizeMake(120,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        subTitleLb:setPosition(v[2],G_VisibleSizeHeight-450)
        self.bgLayer:addChild(subTitleLb,1)
    end
    
    -- 自己的排名
    local myRankBg=LuaCCScale9Sprite:createWithSpriteFrameName("ac_lzjs_rankInfoBg.png",CCRect(49, 16, 2, 2),function () end)
    myRankBg:setAnchorPoint(ccp(0.5,1))
    myRankBg:setPosition(G_VisibleSizeWidth/2,bottomBgSp:getPositionY()+myRankBg:getContentSize().height)
    self.bgLayer:addChild(myRankBg,1)

    G_addSp(myRankBg, ccp(strTb[1][2],myRankBg:getContentSize().height/2), "ac_lzjs_rankNumBg.png", {anchorCcp=ccp(0.5,0.5),childNum=2})
    
    local myRank, myTimes = acZbjldsVoApi:getMyRank()
    local myRankStr = myRank > 0 and myRank or getlocal("ac_zlcb_wsb")
    local myStrTb = {myRankStr,playerVoApi:getPlayerName(),myTimes}
    for k,v in pairs(myStrTb) do
        local subTitleLb=GetTTFLabelWrap(v,G_getLS(22,18),CCSizeMake(180,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        subTitleLb:setPosition(strTb[k][2],myRankBg:getContentSize().height/2)
        myRankBg:addChild(subTitleLb,2)
    end

    if base.tjlb ~= 0 then
        local gotoZbx = function()
            G_closeAllCommonDialog()
            mainUiQuickBtn:showDailyHappy("tjlb")
        end
        G_addBtn(self.bgLayer,self.layerNum,ccp(80,G_SH-240),"","ac_zbjlds_box.png","ac_zbjlds_box.png",gotoZbx,{anchorCcp=ccp(0.5,0.5),touchNum=5})
        G_addLb(self.bgLayer,ccp(80,G_SH-290),getlocal("activity_tjlb_title"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    end
end

function acZbjldsTab2:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize = CCSizeMake(G_VisibleSizeWidth,self.cellH)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellIdx = idx + 1
        local cellData = self.rankList[cellIdx]

        if cellData then

            local cH=107
            local backSprie
            if idx < 3 then
                backSprie = CCSprite:createWithSpriteFrameName("ac_bbw_rank_bkg"..(idx+1)..".png")
            else
                backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_numBkg.png",CCRect(49, 16, 2, 2),function () end)
                backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-27,cH))
            end
            backSprie:setPosition(G_VisibleSizeWidth/2,self.cellH/2)
            cell:addChild(backSprie)

            local titleBkg2 = CCSprite:createWithSpriteFrameName("common_rank"..(idx < 3 and (idx+1) or 4).."Icon.png")
            titleBkg2:setPosition(45, backSprie:getContentSize().height/2)
            backSprie:addChild(titleBkg2)

            if (idx+1)>3 then
                titleBkg2:setRotation(180)
                local rankLb=GetTTFLabel(idx+1,24)
                rankLb:setPosition(45, backSprie:getContentSize().height/2+2)
                backSprie:addChild(rankLb)
            end

            local uid = cellData[1] or 0 --uid
            local sid = cellData[2] or 0 -- server id
            local nameStr = cellData[3] or "" --姓名
            local headPic = cellData[4] or 201
            local borderPic = cellData[5] or ""
            local addPic = cellData[6] or ""
            local times = cellData[7] or 0 --次数

            local params = {}
            params.posX = 100
            params.headWidth = 80
            params.posY = backSprie:getContentSize().height/2+params.headWidth/2
            params.parent = backSprie
            params.pic = headPic
            params.border = borderPic
            params.add = addPic
            G_addPhotoCommon(params)

            local nameLb=GetTTFLabel(getlocal("crossDrill_serverId",{sid}) .. "-" .. nameStr,G_getLS(22,18))
            nameLb:setPosition(backSprie:getContentSize().width/2,backSprie:getContentSize().height/2)
            backSprie:addChild(nameLb)

            local jifenLb=GetTTFLabel(times,G_getLS(22,18))
            jifenLb:setPosition(backSprie:getContentSize().width-100,nameLb:getPositionY())
            backSprie:addChild(jifenLb)

            -- local function checkTvScroll()
            --     if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            --         return true
            --     else
            --         return false
            --     end
            -- end
            -- --奖励 
            -- for k2,v2 in pairs(cellData.rewardList) do
            --     local icon,iconScale
            --     icon,iconScale=G_getItemIcon(v2,60,true,self.layerNum,checkTvScroll)
            --     icon:setTouchPriority(-(self.layerNum-1)*20-3)
            --     icon:setAnchorPoint(ccp(0,0))
            --     icon:setPosition(120+(k2-1)*70,10)
            --     backSprie:addChild(icon)
            --     local numLb=GetTTFLabel("x"..FormatNumber(v2.num),20)
            --     numLb:setAnchorPoint(ccp(1,0))
            --     numLb:setScale(1/iconScale)
            --     numLb:setPosition(icon:getContentSize().width-5,5)
            --     icon:addChild(numLb)
            -- end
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

function acZbjldsTab2:tick()
end

function acZbjldsTab2:refreshTv(resetPos)
    if self and self.bgLayer and self.tv and tolua.cast(self.bgLayer,"CCLayer") then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        if resetPos then
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end
end

function acZbjldsTab2:updateUI()
    local acVo = acZbjldsVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        else
            self:refreshTv(true)
        end
    end
end

function acZbjldsTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    G_rp("public/acBbw/acBbwImages2021")
    G_rp("boatImage/newUI2/newUI_build")
end
