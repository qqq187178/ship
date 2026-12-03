--加入军团领奖小面板
joinAllianceSmallDialog=smallDialog:new()

function joinAllianceSmallDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.dialogWidth=600
	nc.dialogHeight=800
	nc.tv = nil
	nc.joinBtnTab = nil
	nc.dialogLayer = nil
	return nc
end

function joinAllianceSmallDialog:init(layerNum)
	self.isTouch=nil
	self.layerNum=layerNum
	self.dialogLayer=CCLayer:create()

	local function nilFunc()
	end
	self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg5.png", CCRect(266, 60, 1, 1),nilFunc)
    self.bgSize=CCSizeMake(self.dialogWidth,self.dialogHeight)
	self.bgLayer:setContentSize(self.bgSize)
	self:show()

	self.dialogLayer:addChild(self.bgLayer,2)
	self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)

    local titleLb=GetTTFLabel(getlocal("alliance_list_scene_name"),25)
	titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight - 10 - titleLb:getContentSize().height/2+2))
	self.bgLayer:addChild(titleLb)

	local function close()
		if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
			if G_checkClickEnable()==false then
				do return end
			else
				base.setWaitTime=G_getCurDeviceMillTime()
			end
			PlayEffect(audioCfg.mouseClick)
			return self:close()
		end
	end

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width-8,self.dialogHeight-closeBtnItem:getContentSize().height-8))
    self.bgLayer:addChild(self.closeBtn)

	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1), function()end)
	touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
	local rect=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
	touchDialogBg:setContentSize(rect)
	touchDialogBg:setOpacity(180)
	touchDialogBg:setPosition(ccp(0,0))
	self.dialogLayer:addChild(touchDialogBg,1)
    
    local mBkg=G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth*0.5, 68), "newUI_bkg.png", CCRect(25,25,1,1), CCSizeMake(self.dialogWidth-10, 220), {anchorCcp=ccp(0.5,0), chilNum=1} )
    local mBkg2=G_addSp(mBkg, ccp(G_getW(mBkg)*0.5, G_getH(mBkg)), "newUI_bkg4.png", {anchorCcp=ccp(0.5,1)})
    G_addLb(mBkg2, ccp(G_getW(mBkg2)*0.5, G_getH(mBkg2)*0.5), getlocal("award"), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})

    local rewardTab=FormatItem(playerCfg.firstJoinAllianceCfg.reward) or {}
    local reward=rewardTab[1]
    if reward then 
        local scale
        local rewardSp,scale=G_getItemIcon(reward,100,true,layerNum)
        rewardSp:setAnchorPoint(ccp(0.5,0.5))
        rewardSp:setPosition(ccp(80,180))
        self.bgLayer:addChild(rewardSp,3)
        G_addRectFlicker(rewardSp,1.4,1.4)
        rewardSp:setScale(0.9)
    end

    local descTv=G_LabelTableView(CCSize(280,120),getlocal("join_alliance_reward"),22,kCCTextAlignmentLeft)
    descTv:setTableViewTouchPriority(-(layerNum-1)*20-2)
    descTv:setPosition(ccp(140,130))
    self.bgLayer:addChild(descTv,3)
    descTv:setMaxDisToBottomOrTop(50)

    local function rewardHandler(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function rewardCallback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                base.joinReward=1
                if self.menuItemAward then
                    self.menuItemAward:setEnabled(false)
                end
                if sData.data and sData.data.reward then
                    local reward=FormatItem(sData.data.reward)
                    for k,v in pairs(reward) do
                        G_addPlayerAward(v.type,v.key,v.id,tonumber(v.num),false,true)
                    end
                    G_showRewardTip(reward,true)
                end
                self:close()
            end
        end
        socketHelper:allianceOncereward(rewardCallback)
    end
    self.menuItemAward=GetButtonItem("ac_common_btn15.png","ac_common_btn16.png","ac_common_btn16.png",rewardHandler,nil,getlocal("daily_scene_get"),G_getLS(20,18))
    local menuAward=CCMenu:createWithItem(self.menuItemAward)
    menuAward:setPosition(ccp(self.dialogWidth-100,180))
    menuAward:setTouchPriority(-(layerNum-1)*20-4)
    self.bgLayer:addChild(menuAward,3)
    if allianceVoApi:isHasAlliance() and base.joinReward==0 then
        self.menuItemAward:setEnabled(true)
    else
        self.menuItemAward:setEnabled(false)
    end


    local function gotoAllianceHandler(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:close()
        if allianceVoApi:isHasAlliance()==false then
            require "luascript/script/game/scene/gamedialog/allianceDialog/allianceDialog"
            local td=allianceDialog:new(1,3)
            G_AllianceDialogTb[1]=td
            local tbArr={getlocal("alliance_list_scene_list"),getlocal("alliance_list_scene_create")}
            local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("alliance_list_scene_name"),true,3)
            sceneGame:addChild(dialog,3)
            if tag==1 then
                td:tabClick(1)
            end
        else
            allianceEventVoApi:clear()
            local td,tbArr
            if base.allianceNew == 1 then
              require "luascript/script/game/scene/gamedialog/allianceDialogNew/allianceExistDialogNew"
              tbArr = {}
              td=allianceExistDialogNew:new(3)
            else
              require "luascript/script/game/scene/gamedialog/allianceDialog/allianceExistDialog"                              
              tbArr={getlocal("alliance_info_title"),getlocal("alliance_function"),getlocal("alliance_list_scene_list")}
              td=allianceExistDialog:new(1,3)
            end

            G_AllianceDialogTb[1]=td
            local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("alliance_list_scene_name"),true,3)
            sceneGame:addChild(dialog,3)
        end
    end
    local createItem=GetButtonItem("ac_common_btn15.png","ac_common_btn16.png","ac_common_btn16.png",gotoAllianceHandler,1,getlocal("create_alliance"),G_getLS(20,18),101)
    local createdMenu=CCMenu:createWithItem(createItem)
    createdMenu:setPosition(ccp(self.dialogWidth/2-120,25))
    createdMenu:setTouchPriority(-(layerNum-1)*20-4)
    self.bgLayer:addChild(createdMenu)

    local joinItem=GetButtonItem("ac_common_btn17.png","ac_common_btn18.png","ac_common_btn18.png",gotoAllianceHandler,2,getlocal("join_alliance"),G_getLS(20,18),101)
    local joinMenu=CCMenu:createWithItem(joinItem)
    joinMenu:setPosition(ccp(self.dialogWidth/2+120,25))
    joinMenu:setTouchPriority(-(layerNum-1)*20-4)
    self.bgLayer:addChild(joinMenu)

    local selfAlliance=allianceVoApi:getSelfAlliance()
    if selfAlliance then
    	createItem:setEnabled(false)
    	joinItem:setEnabled(false)
    end

    self.joinBtnTab = {}
    local tvH = self.dialogHeight-245 - 54 -40
    local function tvCallBack(...)
		return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(tvCallBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.dialogWidth - 20,tvH),nil)--4是上下间隔
    -- self.tv:setTableViewTouchPriority(-(layerNum-1)*20-4)
    self.tv:setPosition(ccp(10,285))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(80)


    self.noAllianceListTb = GetTTFLabelWrap(getlocal("alliance_noAlliance"),G_t5,CCSizeMake(self.dialogWidth - 20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.bgLayer:addChild(self.noAllianceListTb)
    self.noAllianceListTb:setAnchorPoint(ccp(0.5,0.5))
    self.noAllianceListTb:setPosition(ccp(self.dialogWidth/2,245+tvH/2))
    local list = allianceVoApi:getRecommendList()
    if list and SizeOfTable(list) > 0 then
        self.noAllianceListTb:setVisible(false)
    end
	sceneGame:addChild(self.dialogLayer,layerNum)
	self.dialogLayer:setPosition(getCenterPoint(sceneGame))

	return self.dialogLayer
end

function joinAllianceSmallDialog:eventHandler(handler,fn,idx,cel)
	local addH=0
	if fn=="numberOfCellsInTableView" then
		local list = allianceVoApi:getRecommendList()
		if list then
			return SizeOfTable(list)
		end
		return 0
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.dialogWidth - 20,150+addH)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local function nilFunc()
		end
        local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg.png",CCRect(20, 20, 1, 1),nilFunc)
        backSprie:setContentSize(CCSizeMake(self.dialogWidth - 20,144+addH))
		backSprie:setAnchorPoint(ccp(0,0))
		backSprie:setPosition(ccp(0,0))
		cell:addChild(backSprie)

		local allianceVo
		
 		local rankStr=0
 		local nameStr=""
 		local nameStr=0
 		local valueStr=0
 		-- 军衔旗帜
	    local allianceSp,allianceIcon
        local list = allianceVoApi:getRecommendList()
 		if list and idx < SizeOfTable(list) then
			allianceVo=list[idx+1]
		end

		if allianceVo then
			rankStr=allianceVo.rank or 0
			nameStr=allianceVo.name or ""
			numStr=allianceVo.num or 0
			valueStr=allianceVo.fight or 0

			if allianceVo.allianceFlag and type(allianceVo.allianceFlag)=="table" and SizeOfTable(allianceVo.allianceFlag)==SizeOfTable(allianceFlagCfg.list) then
		        allianceSp,allianceIcon = allianceFlagVoApi:getFlagOnWorldScene(allianceVo.allianceFlag[1],allianceVo.allianceFlag[2],allianceVo.allianceFlag[3],allianceVo.allianceFlag[4])
		    else
		        local flagTb = allianceFlagVoApi:getDefaultFlag(allianceVo.name)
		        allianceSp,allianceIcon = allianceFlagVoApi:getFlagOnWorldScene(flagTb[1],flagTb[2],flagTb[3],flagTb[4])
		    end
		end

	    
	    if allianceSp then
	        allianceSp:setScale(120/allianceSp:getContentSize().height)
	        allianceSp:setAnchorPoint(ccp(0.5,0.5))
	        allianceSp:setPosition(ccp(60,backSprie:getContentSize().height/2-10))
	        backSprie:addChild(allianceSp)

	        allianceIcon:setAnchorPoint(ccp(0.5,0.5))
	        allianceIcon:setPosition(allianceSp:getContentSize().width/2,allianceSp:getContentSize().height/2+15)
	        allianceSp:addChild(allianceIcon,1)

	        local pole = CCSprite:createWithSpriteFrameName("alliancePole.png")
	        pole:setPosition(allianceSp:getContentSize().width/2,allianceSp:getContentSize().height+12)
	        pole:setAnchorPoint(ccp(0.5,1))
	        allianceSp:addChild(pole,-1)
	    end
        
        local ruSize=G_getLS(G_t4,20)
        local nameTitleLabel=GetTTFLabel(getlocal("alliance_scene_alliance_name_title")..":",ruSize)
		nameTitleLabel:setAnchorPoint(ccp(0,0.5))
		nameTitleLabel:setPosition(G_getLS(130,115),backSprie:getContentSize().height/2 + 30)
        nameTitleLabel:setColor(G_subTitleColor)
		backSprie:addChild(nameTitleLabel)

	    -- local nameLabel=GetTTFLabel(nameStr,G_subTitleSize)
        local nameLabel=GetTTFLabelWrap(nameStr,G_getLS(G_t5,18),CCSizeMake(135,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
		nameLabel:setAnchorPoint(ccp(0,0.5))
		nameLabel:setPosition(nameTitleLabel:getPositionX() + nameTitleLabel:getContentSize().width,nameTitleLabel:getPositionY())
 		backSprie:addChild(nameLabel)

 		local valueTitleLabel=GetTTFLabel(getlocal("alliance_scene_alliance_power_title")..":",ruSize)
		valueTitleLabel:setAnchorPoint(ccp(0,0.5))
		valueTitleLabel:setPosition(G_getLS(130,115),backSprie:getContentSize().height/2 - 30)
        valueTitleLabel:setColor(G_subTitleColor)
		backSprie:addChild(valueTitleLabel)

 		local valueLabel=GetTTFLabel(FormatNumber(valueStr),G_getLS(G_t5,18))
		valueLabel:setAnchorPoint(ccp(0,0.5))
		valueLabel:setPosition(valueTitleLabel:getPositionX()+valueTitleLabel:getContentSize().width,valueTitleLabel:getPositionY())
		backSprie:addChild(valueLabel)


		local rankTitleLabel=GetTTFLabel(getlocal("alliance_scene_rank_title")..":",ruSize)
		rankTitleLabel:setAnchorPoint(ccp(0,0.5))
		rankTitleLabel:setPosition(backSprie:getContentSize().width/2 + G_getLS(20,25),backSprie:getContentSize().height/2 + 30)
		rankTitleLabel:setColor(G_subTitleColor)
        backSprie:addChild(rankTitleLabel)

		local rankLabel=GetTTFLabel(rankStr,G_getLS(G_t5,18))
		rankLabel:setAnchorPoint(ccp(0,0.5))
 		rankLabel:setPosition(rankTitleLabel:getPositionX()+rankTitleLabel:getContentSize().width,rankTitleLabel:getPositionY())
 		backSprie:addChild(rankLabel)
		
		local numTitleLabel=GetTTFLabel(getlocal("alliance_scene_alliance_num_title")..":",ruSize)
		numTitleLabel:setAnchorPoint(ccp(0,0.5))
		numTitleLabel:setPosition(backSprie:getContentSize().width/2 + G_getLS(20,25),backSprie:getContentSize().height/2 - 30)
		numTitleLabel:setColor(G_subTitleColor)
        backSprie:addChild(numTitleLabel)

		local numLabel=GetTTFLabel(numStr,G_getLS(G_t5,18))
		numLabel:setAnchorPoint(ccp(0,0.5))
 		numLabel:setPosition(numTitleLabel:getPositionX()+numTitleLabel:getContentSize().width,numTitleLabel:getPositionY())
 		backSprie:addChild(numLabel)

 		local joinBtnStr = getlocal("joinAllianceNow")
        local selfAlliance=allianceVoApi:getSelfAlliance()
        local btnEnabled = true
        local joinAid = allianceVoApi:getJoinAid()
        if joinAid then
            -- print("~~~~~~~~~~~joinAid: ", joinAid,allianceVo.aid)
            if joinAid == allianceVo.aid then
                joinBtnStr = getlocal("alliance_joinAlliance")
            end
            btnEnabled = false
        elseif selfAlliance then
            -- print("~~~~~~~~~~~selfAlliance: ", selfAlliance.aid,allianceVo.aid)
            if selfAlliance.aid == allianceVo.aid then
                joinBtnStr = getlocal("alliance_joinAlliance")
            end
            btnEnabled = false
        else
	    	local hasApply=allianceVoApi:isHasApplyAlliance(allianceVo,false)
	    	if hasApply then
	    		joinBtnStr = getlocal("alliance_list_have_apply")
	    		btnEnabled = false
	    	end
        end
		local function joinHandler(tag,object)
            if self.tv:getIsScrolled()==true then
                do
                    return
                end
            end
			if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end

			PlayEffect(audioCfg.mouseClick)

            if allianceVo.aid then
                if self:checkDomainWarCanJoin(allianceVo)==false then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_war_battle_no_join_1"),30)
                    do return end
                end
                local warType = allianceVoApi:checkIfInWar()
                if warType ~= nil then
                    local warTypeStr = ""
                    if warType == 1 then
                        warTypeStr = getlocal("backstage27015")
                    elseif warType == 2 then
                        warTypeStr = getlocal("backstage27013")
                    end
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),warTypeStr,30)
                    do return end
                end
                local function applyCallback(fn,data)
                    local ret,sData = base:checkServerData(data)
                    if ret==true then
                        -- 清一下军团礼物的数据
                        allianceGiftVoApi:clear()
                        
                        if allianceVo.type==1 then    --1 是需要审批，0 是直接加入
                            if allianceVoApi:requestsIsFull() then
                                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_apply_num_max"),30)
                            else
                                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_shenqingTip",{allianceVo.name}),30)
                                allianceVoApi:addApply(allianceVo.aid)
                                allianceVoApi:setNeedFlag(nil,1)
                            end
                        else
                        	allianceVoApi:setJoinAid(allianceVo.aid)
                            worldScene:updateAllianceName()
                            -- 军团海域刷新
                            if base.allianceDomainSwitch==1 and sData.data and sData.data.territory then
                                local adPosX,adPosY= sData.data.territory[1],sData.data.territory[2]
                                if adPosX and adPosY then
                                    eventDispatcher:dispatchEvent("worldScene.mineChange",{{x=adPosX,y=adPosY}})
                                end
                            end
                        end
                        self:update()
                    end
                end
                socketHelper:allianceJoin(allianceVo.aid, 0 ,applyCallback)
                if self.joinBtnTab[idx+1] then
		    		tolua.cast(self.joinBtnTab[idx+1],"CCMenuItemSprite"):setVisible(false)
		    		tolua.cast(self.joinBtnTab[idx+1],"CCMenuItemSprite"):setEnabled(false)
				end
            end
		end
		local hasApply=allianceVoApi:isHasApplyAlliance(allianceVo)
		local joinBtn = GetButtonItem("ac_common_btn15.png","ac_common_btn16.png","ac_common_btn16.png",joinHandler,idx+100,joinBtnStr,G_getLS(20,18),idx+1)
	    joinBtn:setAnchorPoint(ccp(0.5,0.5))
		local joinMenu=CCMenu:createWithItem(joinBtn)
	    joinMenu:setPosition(ccp(backSprie:getContentSize().width-70,backSprie:getContentSize().height/2))
	    joinMenu:setTouchPriority(-(self.layerNum-1)*20-2)
	    backSprie:addChild(joinMenu,3)
	    self.joinBtnTab[idx+1] = joinBtn
	    joinBtn:setEnabled(btnEnabled)
        return cell
    elseif fn=="ccTouchBegan" then
        isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

function joinAllianceSmallDialog:checkDomainWarCanJoin(allianceData)
    if allianceData==nil or allianceData.name==nil then
        return false
    end
    if allianceDomainVoApi:checkIsDomainWarStart()==true and allianceDomainVoApi:checkOtherAllianceSignUp(allianceData.name)==true then
        return false
    else
        return true
    end
end

function joinAllianceSmallDialog:update()
	if self.tv then
		self.tv:reloadData()
	end
    local list = allianceVoApi:getRecommendList()
    if list and SizeOfTable(list) > 0 then
        self.noAllianceListTb:setVisible(false)
    else
        self.noAllianceListTb:setVisible(true)
    end

	if allianceVoApi:isHasAlliance() and base.joinReward==0 then
        self.menuItemAward:setEnabled(true)
    else
        self.menuItemAward:setEnabled(false)
    end
end
function joinAllianceSmallDialog:tick()

end

function joinAllianceSmallDialog:dispose()
	self.dialogWidth=nil
	self.dialogHeight=nil
	self.tv = nil
	self.joinBtnTab = {}
	self = nil
end
