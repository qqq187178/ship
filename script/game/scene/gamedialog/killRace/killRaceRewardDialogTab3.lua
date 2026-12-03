-- 夺海奇兵 赛季奖励
killRaceRewardDialogTab3={}

function killRaceRewardDialogTab3:new(layerNum)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.rewardTv = nil
    nc.layerNum = nil
    nc.parent = nil
    nc.rewardData = nil -- 奖励数据
    nc.rewardNum = 0 -- 奖励数量
    nc.rowNum = 0 -- 奖励行数
    return nc
end
    
function killRaceRewardDialogTab3:initRewardData()

    local rewardCfg = killRaceCfg.seasonReward
    self.rewardData = {}
    for k,v in pairs(rewardCfg) do
        for kk,vv in pairs(v) do
            local vo = {}
            vo.coinNum = vv[1]
            vo.gemNum = FormatItem(vv[2])
            vo.gemNum = vo.gemNum[1]
            vo.gemNum = vo.gemNum.num
            vo.grade = k
            vo.queue = kk
            table.insert(self.rewardData,vo)
        end
    end
    self.rewardNum = SizeOfTable(self.rewardData)
    self.rowNum = math.ceil(self.rewardNum/3)
end

function killRaceRewardDialogTab3:init(layerNum,parent)

    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    local topBgSp = CCSprite:createWithSpriteFrameName("player_titleBg.jpg")
    topBgSp:setAnchorPoint(ccp(0.5,1))
    topBgSp:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-163))
    topBgSp:setScaleX(0.99)
    self.bgLayer:addChild(topBgSp,1)
    
    local bottomBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("player_bgSmall.png",CCRect(20, 20, 10, 10),function()end)
    bottomBgSp:setContentSize(CCSizeMake(G_VisibleSizeWidth-44,G_VisibleSizeHeight-160-topBgSp:getContentSize().height-33))
    bottomBgSp:setAnchorPoint(ccp(0.5,1))
    bottomBgSp:setPosition(ccp(G_VisibleSizeWidth/2,topBgSp:getPositionY()-topBgSp:getContentSize().height))
    self.bgLayer:addChild(bottomBgSp,1) 
    
    local headerBg = CCSprite:createWithSpriteFrameName("killRace_header_bg.png")
    headerBg:setAnchorPoint(ccp(0.5,1))
    headerBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-170))
    self.bgLayer:addChild(headerBg,2)

    local fontSize = 25
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
        fontSize = 22
    end

    local nowGradeLb = GetTTFLabelWrap(killRaceVoApi:getGradeName(killRaceVoApi:getNowGrade(),killRaceVoApi:getNowQueue()),G_t11,CCSizeMake(G_VisibleSizeWidth-150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    nowGradeLb:setAnchorPoint(ccp(0.5,0.5))
    nowGradeLb:setPosition(getCenterPoint(headerBg))
    headerBg:addChild(nowGradeLb)

    local function infoHandler()
        local td=smallDialog:new()
        local str1 = getlocal("killRace_reward_season_info_1")
        local str2 = getlocal("killRace_reward_season_info_2")
        local str3 = getlocal("killRace_reward_season_info_3")
        local tabStr = {" ",str3,str2,str1," "}
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local infoItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",infoHandler,11)
    infoItem:setPosition(ccp(headerBg:getContentSize().width+15,headerBg:getContentSize().height/2))
    infoItem:setScale(0.9)
    local menu = CCMenu:createWithItem(infoItem)
    menu:setPosition(ccp(0,0))
    menu:setTouchPriority(-(self.layerNum-1)*20-4)
    headerBg:addChild(menu)

    -- 初始化奖励配置
    self:initRewardData()

    local iconWidth = 150
    local nowGradeIconSp = killRaceVoApi:getGradeIcon(killRaceVoApi:getNowGrade(),killRaceVoApi:getNowQueue())
    nowGradeIconSp:setAnchorPoint(ccp(0.5,0.5))
    nowGradeIconSp:setPosition(ccp(G_VisibleSizeWidth/2-100,headerBg:getPositionY()-headerBg:getContentSize().height-iconWidth/2+5))
    nowGradeIconSp:setScale(iconWidth/nowGradeIconSp:getContentSize().width)
    self.bgLayer:addChild(nowGradeIconSp,2)
 
    -- 钻石数
    local rewardCfg = killRaceCfg.seasonReward[killRaceVoApi:getNowGrade()][killRaceVoApi:getNowQueue()]
    local gemReward = FormatItem(rewardCfg[2])
    gemReward = gemReward[1]
    local gemNumLb = GetTTFLabelWrap(getlocal("gem").."x"..gemReward.num,G_t5,CCSizeMake(180,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
    gemNumLb:setAnchorPoint(ccp(0,0))
    gemNumLb:setPosition(ccp(nowGradeIconSp:getPositionX()+iconWidth/2+5,nowGradeIconSp:getPositionY()+5))
    self.bgLayer:addChild(gemNumLb,2)

    -- k币数量
    local kCoinNumLb = GetTTFLabelWrap(getlocal("killRace_k_coin_name").."x"..rewardCfg[1],G_t5,CCSizeMake(150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    kCoinNumLb:setAnchorPoint(ccp(0,1))
    kCoinNumLb:setPosition(ccp(gemNumLb:getPositionX(),nowGradeIconSp:getPositionY()-5))
    self.bgLayer:addChild(kCoinNumLb,2)

    local getItem
    local function getHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if killRaceVoApi:getSeasonStatus()==2 then
            local function getCallBack()
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("receivereward_received_success"),28)
                if gemReward.num and gemReward.num>0 then
                    playerVoApi:setGems(playerVoApi:getGems()+gemReward.num)
                end
                if getItem then
                    -- local lb = tolua.cast(getItem:getChildByTag(11),"CCLabelTTF") 
                    -- if lb then
                    --     lb:setString(getlocal("activity_hadReward"))
                    -- end
                    getItem:setVisible(false)
                    local finishedSp=CCSprite:createWithSpriteFrameName("daily_active_reward_ok.png")
                    finishedSp:setPosition(ccp(G_VisibleSizeWidth-110,nowGradeIconSp:getPositionY()))
                    self.bgLayer:addChild(finishedSp,1)
                end
                if self.parent then
                    self.parent:refreshTabRedIcon()
                end
            end
            -- 段位写死为1，是赛季奖励
            killRaceVoApi:requestSeasonRewardGet(getCallBack,killRaceVoApi:getNowGrade(),killRaceVoApi:getNowQueue())
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("killRace_reward_season_get_prompt"),28)
        end
    end
    local canReceive = false -- 是否可领取
    local btnStr = "" -- 按钮文字
    -- 青铜无奖励，所以index=1的领取标识留给赛季奖励
    if killRaceVoApi:getGradeRewardFlag(1)==1 then
        btnStr = getlocal("activity_hadReward")
    else
        btnStr = getlocal("daily_scene_get")
        canReceive = true
    end
    if canReceive==false then
        local finishedSp=CCSprite:createWithSpriteFrameName("daily_active_reward_ok.png")
        finishedSp:setPosition(ccp(G_VisibleSizeWidth-110,nowGradeIconSp:getPositionY()))
        self.bgLayer:addChild(finishedSp,1)
    else
        getItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",getHandler,nil,btnStr,25,11)
        getItem:setPosition(ccp(G_VisibleSizeWidth-110,nowGradeIconSp:getPositionY()))
        getItem:setScale(0.7)
        getItem:setEnabled(canReceive)
        local menu = CCMenu:createWithItem(getItem)
        menu:setPosition(ccp(0,0))
        menu:setTouchPriority(-(self.layerNum-1)*20-4)
        self.bgLayer:addChild(menu,2)
    end

    self:initTableView()

    return self.bgLayer
end

function killRaceRewardDialogTab3:initTableView()
	local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local height=0
    self.rewardTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-50,G_VisibleSizeHeight-410),nil)
    self.rewardTv:setTableViewTouchPriority(-(self.layerNum-1)*20-2)
    self.rewardTv:setPosition(ccp(25,33))
    self.bgLayer:addChild(self.rewardTv,2)
    self.rewardTv:setMaxDisToBottomOrTop(120)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function killRaceRewardDialogTab3:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.rowNum
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize=CCSizeMake(G_VisibleSizeWidth-50,240)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local fontSize = 25
        if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
            fontSize = 22
        end
        -- 起始idx
        local startIdx = self.rewardNum-idx*3
        -- 一行三个
        for k=startIdx,startIdx-2,-1 do
            local rewardItem = self.rewardData[k]
            if rewardItem then

                -- 背景
                local backSprie = CCSprite:createWithSpriteFrameName("superEquipIconBg3.png")
                local bgWidth,bgHeight = backSprie:getContentSize().width,backSprie:getContentSize().height
                backSprie:setAnchorPoint(ccp(0,0.5))
                backSprie:setPosition(ccp(1.5+(startIdx-k)*(bgWidth+3),120))
                cell:addChild(backSprie,1)

                -- 段位名称
                local gradNameLb = GetTTFLabelWrap(killRaceVoApi:getGradeName(rewardItem.grade,rewardItem.queue),G_t4,CCSizeMake(bgWidth-15,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                gradNameLb:setAnchorPoint(ccp(0.5,0.5))
                gradNameLb:setPosition(ccp(bgWidth/2,bgHeight-5-gradNameLb:getContentSize().height/2-5))
                backSprie:addChild(gradNameLb)

                -- 段位图标
                local iconWidth = 120
                local gradeIconSp = killRaceVoApi:getGradeIcon(rewardItem.grade,rewardItem.queue)
                gradeIconSp:setAnchorPoint(ccp(0.5,0.5))
                gradeIconSp:setPosition(ccp(bgWidth/2,bgHeight/2+15))
                gradeIconSp:setScale(iconWidth/gradeIconSp:getContentSize().width)
                backSprie:addChild(gradeIconSp)

                -- 钻石
                local gemNumLb = GetTTFLabelWrap(getlocal("gem").."x"..rewardItem.gemNum,G_t11,CCSizeMake(bgWidth-5,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
                gemNumLb:setAnchorPoint(ccp(0.5,0))
                gemNumLb:setPosition(ccp(bgWidth/2,33))
                backSprie:addChild(gemNumLb)

                -- k币
                local kCoinNumLb = GetTTFLabelWrap(getlocal("killRace_k_coin_name").."x"..rewardItem.coinNum,G_t11,CCSizeMake(bgWidth-5,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
                kCoinNumLb:setAnchorPoint(ccp(0.5,1))
                kCoinNumLb:setPosition(ccp(bgWidth/2,33))
                backSprie:addChild(kCoinNumLb)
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

function killRaceRewardDialogTab3:dispose()
    
    if self.bgLayer then
	    self.bgLayer:removeFromParentAndCleanup(true)
	  	self.bgLayer = nil
	end

	self.layerNum = nil
	self.parent = nil
	self.rewardTv = nil
    self.rewardData = nil -- 奖励数据
    self.rewardNum = nil -- 奖励数量
end


