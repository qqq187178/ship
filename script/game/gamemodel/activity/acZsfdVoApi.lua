acZsfdVoApi={}

function acZsfdVoApi:getAcVo()
	return activityVoApi:getActivityVo("zsfd")
end

function acZsfdVoApi:updateData(data)
	local vo = self:getAcVo()
	vo:updateSpecialData(data)
	activityVoApi:updateShowState(vo)
end

function acZsfdVoApi:canReward()
	local vo = self:getAcVo()
	if vo ~= nil  and vo.task ~= nil then
		for k,v in pairs(vo.acCfg.taskList) do
			local cfg = v
			local info = vo.task[cfg.index]
			if info[1] >= cfg.para and info[2] == 0 then
				return true
			end
		end
	end
	return false
end


function acZsfdVoApi:getTaskInfo()
	local vo = self:getAcVo()

	local tb = {}
	for k,v in pairs(vo.acCfg.taskList) do
		local cfg = v
		local info = vo.task[cfg.index]
		local sortIdx = cfg.index
		if info[2] > 0 then
			sortIdx = cfg.index + 1000
		elseif info[1] >= cfg.para then
			sortIdx = cfg.index + 10
		else
			sortIdx = cfg.index + 100
		end
		table.insert(tb, {cfg = cfg, info = info, sortIdx = sortIdx})
	end
    
    local function sortFun(a,b)
		return a.sortIdx<b.sortIdx
	end
	table.sort(tb, sortFun)

	return tb
end

function acZsfdVoApi:showDialog(layerNum)
	local  vo = self:getAcVo()
	local acTitle = "activity_zsfd_title"
	if vo and vo.version == 2 then
		acTitle = "activity_zsfd_title_v2"
	elseif vo and vo.version == 3 then
		acTitle = "activity_zsfd_title_v3"
	elseif vo and vo.version == 4 then
		acTitle = "activity_zsfd_title_v4"
	end
	local openDialog = acZsfdDialog:new()
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal(acTitle), true, layerNum);
	sceneGame:addChild(vd,layerNum + 1)
end


-- 赠送福袋
function acZsfdVoApi:showSelectRedBagDialog(layerNum,tag,sendSuccessFun)
    local function selectChannelFun(useChannel)
        self.channelType = useChannel or 1
    end
	local function sendRedPacketsHander()
		local function useCallback(fn,data)
			local ret,sData = base:checkServerData(data)
			if ret == true then
				acZsfdVoApi:updateData(sData.data.zsfd)
				local fudaiId = sData.data.zsfd.fudaiKey
				local vo = self:getAcVo()
				local cfg = vo.acCfg
				local fudaiTs = sData.ts + cfg.bagTime
				if sData.data.zsfd.rewards then
					FormatItem2(sData.data.zsfd.rewards, true, true)
				end
                local vo = self:getAcVo()
                vo.sendNum = sData.data.zsfd.sendNum
				base.lastSendTime = base.serverTime
				local sender = playerVoApi:getUid()
				local senderName = playerVoApi:getPlayerName()
				local selfAid
				local selfAlliance = allianceVoApi:getSelfAlliance()
				if(selfAlliance ~= nil)then
					selfAid = selfAlliance.aid
				end
				
				local message = getlocal("activity_zsfd_chat_msg")
				if vo and vo.version == 2 then
					message = getlocal("activity_zsfd_chat_msg_v2")
				elseif vo and vo.version == 3 then
					message = getlocal("activity_zsfd_chat_msg_v3")
				elseif vo and vo.version == 4 then
					message = getlocal("activity_zsfd_chat_msg_v4")
				end
				local subType = 1
				if self.channelType == 2 then
					subType = 3
				end
				
				local params = playerVoApi:getPlayerDataForChatMsg(subType,1,message)
				params["fudai"] = fudaiId
				params["fudaiTs"] = fudaiTs
			   
				local aid = playerVoApi:getPlayerAid()
				if self.channelType== 1 then
					chatVoApi:sendChatMessage(1,sender,senderName,0,"",params)
				elseif aid then
					if selfAid then
						params["fudaiAid"] = selfAid
					end
					chatVoApi:sendChatMessage(aid+1,sender,senderName,0,"",params)
				end
				local sendsuessstr = "luckybag_shareSuccess"
				if vo and vo.version == 2 then
					sendsuessstr = "luckybag_v2_shareSuccess"
				elseif vo and vo.version == 3 then
					sendsuessstr = "luckybag_v3_shareSuccess"
				elseif vo and vo.version == 4 then
					sendsuessstr = "luckybag_v4_shareSuccess"
				end
				smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal(sendsuessstr..self.channelType),30) 
				if sendSuccessFun then
					sendSuccessFun(self.channelType, fudaiId)
				end
			end
		end
        socketHelper:zsfd_send(self.channelType, useCallback)
	end
	local vo = self:getAcVo()
	if vo.version == 1 then
    	self:initRedBagTypeDialog("ac_zsfd_fd_bg.png",CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,layerNum,selectChannelFun, sendRedPacketsHander)
	elseif vo.version == 2 then
		self:initRedBagTypeDialog("ac_zsfd_fd_bg_2.png",CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,layerNum,selectChannelFun, sendRedPacketsHander)
	elseif vo.version == 3 then
		self:initRedBagTypeDialog("ac_zsfd_fd_bg_3.png",CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,layerNum,selectChannelFun, sendRedPacketsHander)
	elseif vo.version == 4 then
		self:initRedBagTypeDialog("ac_zsfd_fd_bg_4.png",CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,layerNum,selectChannelFun, sendRedPacketsHander)
	elseif vo.version == 5 then
		self:initRedBagTypeDialog("ac_zsfd_fd_bg.png",CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,layerNum,selectChannelFun, sendRedPacketsHander)
	end
end

function acZsfdVoApi:initRedBagTypeDialog(bgSrc,fullRect,inRect,isuseami,layerNum,callBackHandler, callBack)
    self.isTouch=false
    self.isUseAmi=isuseami
    local isHasAlliance = false

	if allianceVoApi:isHasAlliance() then
        isHasAlliance = true
    end

    local function touchHandler()
    
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,touchHandler)
    self.dialogLayer=CCLayer:create()
	local size = dialogBg:getContentSize()
    
    self.bgLayer = dialogBg

    local function touchDialog()
      
    end

    local function nilFunc()
    	self:close()
	end

    local topBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc)
	topBg:setTouchPriority(-(layerNum-1)*20-6)
	local rect=CCSizeMake(640,320)
	topBg:setContentSize(rect)
	topBg:setOpacity(0)
	topBg:setAnchorPoint(ccp(0,0))
	topBg:setPosition(ccp(0,self.bgLayer:getContentSize().height))
	dialogBg:addChild(topBg)

    local bottomBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc)
	bottomBg:setTouchPriority(-(layerNum-1)*20-6)
	local rect=CCSizeMake(640,320)
	bottomBg:setContentSize(rect)
	bottomBg:setOpacity(0)
	bottomBg:setAnchorPoint(ccp(0,0))
	bottomBg:setPosition(ccp(0,-330))
	dialogBg:addChild(bottomBg)

    
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true);
    
    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end

    local titleSize = 40
    local offX = 0
    if G_isLongLanguage() == true then
        titleSize = 30
        offX = 30
    end
	local worldItem = nil
	local allianceItem = nil
    local clickTag = 1
    local function sendReportHandler(tag,object)
         PlayEffect(audioCfg.mouseClick)
		 clickTag = tag
		 if tag == 1 then
			worldItem:setEnabled(false)
			allianceItem:setEnabled(true)
		 else
			allianceItem:setEnabled(false)
			worldItem:setEnabled(true)
		 end
			
    end
	local function handsel()
		if callBackHandler ~=nil then
        	callBackHandler(clickTag)
        end
		callBack();
        self:close()

	end
	local zsbtnstr = "activity_zsfd_zengsong"
	local vo = acZsfdVoApi:getAcVo()
	if vo and vo.version == 2 then
		zsbtnstr = "activity_zsfd_zengsong_v2"
	elseif vo and vo.version == 3 then
		zsbtnstr = "activity_zsfd_zengsong_v3"
	elseif vo and vo.version == 4 then
		zsbtnstr = "activity_zsfd_zengsong_v4"
	end
	local btn = G_addBtn(dialogBg, layerNum, ccp(size.width/2 + 40, 50), getlocal(zsbtnstr), "ac_zsfd_cBtn.png", "ac_zsfd_cBtnDown.png", handsel, {anchorCcp=ccp(0.5,0.5), tag=0, childNum=2, touchNum = 15})
    worldItem = GetButtonItem("ac_zsfd_world_g.png","ac_zsfd_world_l.png","ac_zsfd_world_l.png",sendReportHandler,1,getlocal(""),25 , nil, nil, nil,nil, true)
    local worldMenu=CCMenu:createWithItem(worldItem);
    worldMenu:setPosition(ccp(size.width/2 + 60, 200))
    worldMenu:setTouchPriority(-(layerNum-1)*20-2);
    dialogBg:addChild(worldMenu)
	worldItem:setEnabled(false)
	local worldLbBg = G_addSp(worldItem, ccp(20, 100), "ac_zsfd_lb_bg.png", {scale=1, anchorCcp=ccp(0,0.5), layerNum})
    G_addLb(worldLbBg, ccp(15,12), getlocal("activity_zsfd_btn_world"), 20, {anchorCcp=ccp(0,0.5), fColor = ccc3(45, 29, 29)})


    if isHasAlliance == true then
        allianceItem=GetButtonItem("ac_zsfd_alliance_g.png","ac_zsfd_alliance_l.png","ac_zsfd_alliance_l.png",sendReportHandler,2,getlocal(""),25,nil,nil,nil,nil,true)
        local allianceMenu=CCMenu:createWithItem(allianceItem);
        allianceMenu:setPosition(ccp(size.width/2 + 80,260))
        allianceMenu:setTouchPriority(-(layerNum-1)*20-2);
        dialogBg:addChild(allianceMenu)
		local allianceLbBg = G_addSp(allianceItem, ccp(20, 100), "ac_zsfd_lb_bg.png", {scale=1, anchorCcp=ccp(0,0.5), layerNum})
   		G_addLb(allianceLbBg, ccp(15,12), getlocal("activity_zsfd_btn_alliance"), 20, {anchorCcp=ccp(0,0.5), fColor = ccc3(45, 29, 29)})

        worldMenu:setPosition(ccp(size.width/2+ 40,140))
    end

    local function touchLuaSpr()
         
    end

    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)
    
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
    return self.dialogLayer
end

function acZsfdVoApi:close()
	if self.dialogLayer and tolua.cast(self.dialogLayer,"CCSprite") then
		self.dialogLayer:removeFromParentAndCleanup(true)
		self.dialogLayer=nil
	end
end

--存储福袋数据
function acZsfdVoApi:setFudaiInformation(bagId, bagstatus) -- bagStatus 0 未领取 1 已领取 2 领完了 空了
	local zoneId = base.curZoneID -- 服id
    local uid = playerVoApi:getUid() --玩家uid
	local key = zoneId.."@"..uid.."@"..bagId
	CCUserDefault:sharedUserDefault():setStringForKey(key, bagstatus)
	CCUserDefault:sharedUserDefault():flush()	
end

function acZsfdVoApi:getFudaiInformation(bagId)
	local zoneId = base.curZoneID -- 服id
    local uid = playerVoApi:getUid() --玩家uid
	local key = zoneId.."@"..uid.."@"..bagId
	local status = CCUserDefault:sharedUserDefault():getStringForKey(key)
	if status ~= nil and status ~= "" then
		return tonumber(status)
	end
end

function acZsfdVoApi:showluckyBagReward()
  	local vo = self:getAcVo()
	local btnTb={{name=getlocal("confirm"),callback=function()end}}
	local sbReward = FormatItem(zsfdCfg["cfg"..vo.version].luckbag, true, true)
	print(vo.version)
	G_dayin(sbReward)
	local titleStr=getlocal("activity_zsfd_chat_msg")
	local desStr=getlocal("activity_zsfd_fudai_show_dec")
	if vo and vo.version == 2 then
		titleStr = getlocal("activity_zsfd_chat_msg_v2")
		desStr=getlocal("activity_zsfd_fudai_show_dec_v2")
	elseif vo and vo.version == 3 then
		titleStr = getlocal("activity_zsfd_chat_msg_v3")
		desStr=getlocal("activity_zsfd_fudai_show_dec_v3")
	elseif vo and vo.version == 4 then
		titleStr = getlocal("activity_zsfd_chat_msg_v4")
		desStr=getlocal("activity_zsfd_fudai_show_dec_v4")
	end

	bagVoApi:showPropDisplaySmallDialog(8,sbReward,titleStr,desStr,btnTb)

end