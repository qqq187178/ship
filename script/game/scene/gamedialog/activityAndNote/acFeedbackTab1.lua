acFeedbackTab1=commonDialog:new()

function acFeedbackTab1:new()
	local nc={}
    setmetatable(nc, self)
	self.__index=self
    self.data = {}
    self.page = 1

	return nc
end	

function acFeedbackTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    local acVo=acFeedbackVoApi:getAcVo()
    self.data = acVo.rewardTb.taskList[self.page]
    self:initView()
    self:initTableView()
    return self.bgLayer
end

function acFeedbackTab1:initView()
    local acVo=acFeedbackVoApi:getAcVo()
    local yPosOffset = 0
    if G_isIphone5()==true or G_isIphoneX() == true then
        yPosOffset=1136-960
    end

    local function bgClick( ... )
        -- body
    end
    local backSprite=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(10, 10, 1, 1),bgClick)
    backSprite:setContentSize(CCSizeMake(580,164+50))
    backSprite:setAnchorPoint(ccp(0.5,1))
    backSprite:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-162))
    self.bgLayer:addChild(backSprite)
    backSprite:setTouchPriority(-(self.layerNum-1)*20-6)

    local backSpriteMask=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(10, 10, 1, 1),bgClick)
    backSpriteMask:setContentSize(CCSizeMake(590,500))
    backSpriteMask:setAnchorPoint(ccp(0.5,0))
    backSpriteMask:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-162))
    self.bgLayer:addChild(backSpriteMask)
    backSpriteMask:setTouchPriority(-(self.layerNum-1)*20-3)
    backSpriteMask:setOpacity(0)

    local acVo=acFeedbackVoApi:getAcVo()
    local timeStr=activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt)
    local messageLabel=GetTTFLabel(getlocal("activity_timeLabel")..timeStr,G_t25)
    messageLabel:setAnchorPoint(ccp(0.5,1))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight-182))
    self.bgLayer:addChild(messageLabel)
    messageLabel:setColor(ccc3(243,209,92))
    
    local desTv,desLabel=G_LabelTableView(CCSizeMake(G_VisibleSizeWidth-90-50,80),getlocal("activity_feedback_tab1_desc",{acVo.vip[1],acVo.vip[2]}),20,kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(90/2,G_VisibleSizeHeight-268-30))
    -- desTv:setAnchorPoint(ccp(0.5,1))
    desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-6)
    desTv:setMaxDisToBottomOrTop(100)
    -- desLabel:setColor(ccc3(254,246,206))

    local plusDescLb = GetTTFLabelWrap(getlocal("activity_feedback_vip_plus_desc",{playerVoApi:getVipLevel(),acVo.vip[1],acVo.plus[1]*100,acVo.vip[2],acVo.plus[2]*100}),20,CCSizeMake(G_VisibleSizeWidth-40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    plusDescLb:setPosition(45,G_VisibleSizeHeight-300)
    plusDescLb:setAnchorPoint(ccp(0,1))
    self.bgLayer:addChild(plusDescLb)
    plusDescLb:setColor(ccc3(103,237,113))
    self.plusDescLb = plusDescLb
end

function acFeedbackTab1:initTableView()
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-50,G_VisibleSizeHeight-330-40-50),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(30,40))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)
end

function acFeedbackTab1:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return #self.data
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(G_VisibleSizeWidth-60,186)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("acFeedback_listBg.png",CCRect(1, 67, 70, 1),function () end)
        backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,186-16))
        backSprie:setPosition(ccp(0,186/2))
        backSprie:setAnchorPoint(ccp(0,0.5))
        backSprie:setTouchPriority(-(self.layerNum-1)*20-1)    
        cell:addChild(backSprie,1)

        local acVo=acFeedbackVoApi:getAcVo()
        local data = self.data[idx+1]
        local vipPlus,vipPlusLv = acFeedbackVoApi:getVipPlus()
        local progress = acVo.task[self.page][data.type][1]
        local isGet = acVo.task[self.page][data.type][2]

        local fontSize = 22
        if G_isLongLanguage() then
            fontSize = 20
        end
        local descLb = GetTTFLabelWrap(getlocal("activity_feedback_"..data.type,{progress,data.price[1]}),fontSize,CCSizeMake(400,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop,"Helvetica-Bold")
        descLb:setPosition(20,186-23)
        descLb:setAnchorPoint(ccp(0,1))
        backSprie:addChild(descLb)
        descLb:setColor(ccc3(101,227,254))

        -- local vipPlusDesc,vipPlusLvDesc = acFeedbackVoApi:getVipPlusDesc()
        -- if(vipPlusDesc==0 and vipPlusLvDesc==0)then
        -- else
        --     local plusDescLb = GetTTFLabelWrap(getlocal("activity_feedback_vip_plus_desc",{vipPlusLvDesc,vipPlusDesc*100}),fontSize-2,CCSizeMake(400,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentTop)
        --     plusDescLb:setPosition(G_VisibleSizeWidth-70,186-23)
        --     plusDescLb:setAnchorPoint(ccp(1,1))
        --     backSprie:addChild(plusDescLb)
        --     plusDescLb:setColor(ccc3(103,237,113))
        -- end

        local function checkTvScroll()
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                return true
            else
                return false
            end
        end

        local award=FormatItem(data.reward)
        local vipItem = {num=data.vippoint,desc="activity_feedback_vip_item_desc",type="u",name=getlocal("activity_feedback_vip_item_name")--[[,iconbg="Icon_BG.png"]],pic="acFeedback_vipIcon.png"}
        table.insert(award,1,vipItem)
        -- print_r(award)
        for j=1,#award do
            award[j].num = math.floor(award[j].num*(1+vipPlus))
            local icon,iconScale=G_getItemIcon(award[j],80,true,self.layerNum,checkTvScroll)
            icon:setTouchPriority(-(self.layerNum-1)*20-2)
            icon:setAnchorPoint(ccp(0,0.5))
            icon:setPosition(ccp(20+(j-1)*90,65))
            backSprie:addChild(icon)

            local numLabel=GetTTFLabel("x"..FormatNumber(award[j].num),18/iconScale)
            numLabel:setAnchorPoint(ccp(1,0))
            numLabel:setPosition(icon:getContentSize().width-10,0)
            icon:addChild(numLabel,1)
        end

        local btnType=1 --1前往 2可领取 3已领取
        local btnStr = getlocal("activity_heartOfIron_goto")
        if(progress>=data.price[1] and isGet==0)then -- 可领取且未领取
            btnStr = getlocal("daily_scene_get")
            btnType = 2
        elseif(isGet==1)then --已领取
            btnStr = getlocal("activity_hadReward")
            btnType = 3
        end

        local function listBtnCallback()
            PlayEffect(audioCfg.mouseClick)
            
            if(btnType==1)then
                G_goToDialog(data.type,self.layerNum+1,true)
            elseif(btnType==2)then
                local function getRewardCallback(fn,data)
                    local ret,sData=base:checkServerData(data)
                    print_r(sData,"listBtnCallback")
                    if ret==true then
                        acVo:updateSpecialData(sData.data.feedback)
                        local award={}
                        for k,v in pairs(sData.data.reward) do
                            local obj=FormatItem(v)[1]
                            table.insert(award,obj)
                            G_addPlayerAward(obj.type, obj.key, obj.id,tonumber(obj.num),nil,true)
                        end
                        G_showRewardTip(award,true)
                        self:updateUI()
                        playerVo.vipPoint = playerVo.vipPoint + sData.data.vippoint
                    end
                end
                socketHelper:feedback_gift(self.page,data.type,getRewardCallback)
            end
        end
        local btnItem
        if(btnType==1)then
            btnItem = GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",listBtnCallback,nil," ",G_t8)
        else
            btnItem = GetButtonItem("allianceshare_green.png","allianceshare_green2.png","allianceshare_green2.png",listBtnCallback,nil," ",G_t8)
        end
        btnItem:setScaleX(140/btnItem:getContentSize().width)
        btnItem:setScaleY(63/btnItem:getContentSize().height)
        local btnMenu=CCMenu:createWithItem(btnItem);
        btnMenu:setPosition(ccp(490,60))
        btnMenu:setTouchPriority(-(self.layerNum-1)*20-5);
        backSprie:addChild(btnMenu)

        local btnLabel=GetTTFLabel(btnStr,25)
        btnLabel:setAnchorPoint(ccp(0.5,0.5))
        btnLabel:setPosition(490,60)
        backSprie:addChild(btnLabel,1)

        if(btnType==3)then --已领取
            btnItem:setEnabled(false)
        else
            btnItem:setEnabled(true)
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


function acFeedbackTab1:updateUI()
    local acVo=acFeedbackVoApi:getAcVo()

    local recordPoint=self.tv:getRecordPoint()
    self.tv:reloadData()
    self.tv:recoverToRecordPoint(recordPoint)

    if(self.plusDescLb)then
        self.plusDescLb:setString(getlocal("activity_feedback_vip_plus_desc",{playerVoApi:getVipLevel(),acVo.vip[1],acVo.plus[1]*100,acVo.vip[2],acVo.plus[2]*100}))
    end
end

function acFeedbackTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end