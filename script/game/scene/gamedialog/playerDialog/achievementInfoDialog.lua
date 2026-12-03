--指定成就线的成就信息
achievementInfoDialog=commonDialog:new()

--atype：1个人，2全服，avtId成就线的id，selectIdx跳转的成就id
function achievementInfoDialog:new(atype,avtId,parent,selectIdx)
	local nc={
		atype=atype,
		avtId=avtId,
		parent=parent,
		selectIdx=selectIdx,
	}
	setmetatable(nc,self)
	self.__index=self
   	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/avtImages.plist") 
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/avtImages2.plist")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	return nc
end

function achievementInfoDialog:reloadData()
	if self.atype==2 then
		self.subIndex=1
		self.index=1
	end
	self.canActivateTb=nil
	if self.tv then
		local recordPoint=self.tv:getRecordPoint()
		self.tv:reloadData()
		self.tv:recoverToRecordPoint(recordPoint)
	end
end

function achievementInfoDialog:initTableView()
	self.panelLineBg:setVisible(false)
	if self.atype==1 then
		self.avtCfg=achievementVoApi:getPersonAvtCfgById(self.avtId)
	elseif self.atype==2 then
		self.avtCfg=achievementVoApi:getServerAvtCfgById(self.avtId)
		self.subIndex=1
		self.index=1
	end
	self.canActivateTb=nil

	-- local avtEffectLevel=achievementVoApi:getNextEffectUnlockLv()

	local function buttonHandler(tag,obj)
    	if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        achievementVoApi:socketAchievementReward(self.atype,self.avtId,function()
        	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("achievement_reward_tip"),30)

        	if self and self.canActivateTb then
        		self.button:setEnabled(false)
        		for k, v in pairs(self.canActivateTb) do
        			local _callback
        			local _cupIcon=v[1]
        			local _reward=v[2]
        			if k==SizeOfTable(self.canActivateTb) then
        				_callback=function()
        				    if self then
	        					-- if achievementVoApi:getAchievementLv()>=avtEffectLevel and self.parent and self.parent.showMainLayer then
	        					-- 	self:close()
	        					-- 	self.parent:showMainLayer()
	        					-- else
		        					self:reloadData()
		        				-- end
		        			end
        				end
        			end
        			G_playBoomAction(_cupIcon,ccp(_cupIcon:getContentSize().width/2,_cupIcon:getContentSize().height/2),_callback,0.6,1.8)
        			if _reward then
        				local rewardTb=FormatItem(_reward)
        				for m,n in pairs(rewardTb) do
                            G_addPlayerAward(n.type,n.key,n.id,tonumber(n.num),nil,true)
                        end
        			end
        		end
        	end

        end)
    end
    self.button=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",buttonHandler,11,getlocal("achievement_info_buttonStr"),G_getLS(24,18))
    local menu=CCMenu:createWithItem(self.button)
    menu:setTouchPriority(-(self.layerNum-1)*20-4)
    menu:setPosition(ccp(G_VisibleSizeWidth/2,60))
    self.bgLayer:addChild(menu)
    self.button:setEnabled(false)

	local function tvCallBack(...)
		return self:eventHandler(...)
	end
	local hd=LuaEventHandler:createHandler(tvCallBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight-210),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(0,120)
    self.tv:setMaxDisToBottomOrTop(100)
    self.bgLayer:addChild(self.tv)
end

function achievementInfoDialog:getCellNum()
	if self.cellNum==nil then
		self.cellNum=0
		if self.avtCfg then
			if self.atype==1 then
				self.cellNum=SizeOfTable(self.avtCfg.needNum)
			elseif self.atype==2 then
				for k, v in pairs(self.avtCfg.num) do
					self.cellNum=self.cellNum+SizeOfTable(v)
				end
			end
		end
	end
    return self.cellNum
end

function achievementInfoDialog:getDesc(needNum,subNeedNum)
	local descStr
	--needType 1:总个数, 2:总等级
	if self.avtCfg.type=="armor" then --装甲矩阵
		local _color=self.avtCfg.color
		local _needType=self.avtCfg.needType
		local personAvtCfg
		if self.atype==2 then
			local personAvtCfg=achievementVoApi:getPersonAvtCfgById(self.avtId)
			_color=personAvtCfg.color
			_needType=personAvtCfg.needType
		end

		local params={}

		table.insert(params,getlocal("armorMatrix_color_".._color))
		if self.atype==2 then
			table.insert(params,subNeedNum)
		end
		table.insert(params,needNum)
		descStr=getlocal("achievement_armor_"..self.atype.."_infoDes_".._needType,params)
	elseif self.avtCfg.type=="sequip" then --军徽
		local _color=self.avtCfg.color
		local _addLvStr=self.avtCfg.level and ("+"..self.avtCfg.level) or ""
		if self.atype==2 then
			local personAvtCfg=achievementVoApi:getPersonAvtCfgById(self.avtId)
			_color=personAvtCfg.color
			_addLvStr=personAvtCfg.level and ("+"..personAvtCfg.level) or ""
		end

		local params={}

		table.insert(params,getlocal("armorMatrix_color_".._color))
		table.insert(params,_addLvStr)
		if self.atype==2 then
			table.insert(params,subNeedNum)
		end
		table.insert(params,needNum)
		descStr=getlocal("achivement_sequip_"..self.atype.."_infoDes",params)
	elseif self.avtCfg.type=="alienweapon" then --超级武器
		local params={}

		local _subType=self.avtCfg.subType
		if self.atype==2 then
			local personAvtCfg=achievementVoApi:getPersonAvtCfgById(self.avtId)
			_subType=personAvtCfg.subType
			table.insert(params,subNeedNum)
		end
		table.insert(params,needNum)

		if _subType=="c" then
			descStr=getlocal("achivement_weapon_"..self.atype.."_infoDes_2",params)
		else
			descStr=getlocal("achivement_weapon_"..self.atype.."_infoDes_1",params)
		end
	elseif self.avtCfg.type=="userkillrace" then--夺海奇兵
		local _color=self.avtCfg.color
		local _needType=self.avtCfg.needType
		local personAvtCfg
		if self.atype==2 then
			local personAvtCfg=achievementVoApi:getPersonAvtCfgById(self.avtId)
			_color=personAvtCfg.color
			_needType=personAvtCfg.needType
		end

		local params={}
        if _color then
			table.insert(params,getlocal("killRace_grade_".._color))
		end

		if self.atype==2 then
			table.insert(params,subNeedNum)
		end
		table.insert(params,needNum)
		if _color then
			descStr=getlocal("achievement_killRace_"..self.atype.."_infoDes_1",params)
		else
			descStr=getlocal("achievement_killRace_"..self.atype.."_infoDes_2",params)
		end
	elseif self.avtCfg.type=="plane" then--飞机
		local _color=self.avtCfg.color
		local _needType=self.avtCfg.needType
		local personAvtCfg
		if self.atype==2 then
			local personAvtCfg=achievementVoApi:getPersonAvtCfgById(self.avtId)
			_color=personAvtCfg.color
			_needType=personAvtCfg.needType
		end

		local params={}
		if self.atype==2 then
			table.insert(params,subNeedNum)
		end
		table.insert(params,needNum)
		descStr=getlocal("achievement_plane_"..self.atype.."_infoDes_".._needType,params)
	elseif self.avtCfg.type=="overload" then--战机零件
		local _color=self.avtCfg.color
		local _needType=self.avtCfg.needType
		local personAvtCfg
		if self.atype==2 then
			local personAvtCfg=achievementVoApi:getPersonAvtCfgById(self.avtId)
			_color=personAvtCfg.color
			_needType=personAvtCfg.needType
		end

		local params={}
		if self.atype==2 then
			table.insert(params,subNeedNum)
		end
		table.insert(params,needNum)
		descStr=getlocal("achievement_overload_"..self.atype.."_infoDes_".._needType,params)
	elseif self.avtCfg.type=="badge" then--徽章
		local _color=self.avtCfg.color
		local _needType=self.avtCfg.needType
		local personAvtCfg
		if self.atype==2 then
			local personAvtCfg=achievementVoApi:getPersonAvtCfgById(self.avtId)
			_color=personAvtCfg.color
			_needType=personAvtCfg.needType
		end

		local params={}
		if self.atype==2 then
			table.insert(params,subNeedNum)
		end
		table.insert(params,needNum)
		descStr=getlocal("achievement_badge_"..self.atype.."_infoDes_".._needType,params)
	elseif self.avtCfg.type=="component" then--组件
		local _color=self.avtCfg.color
		local _needType=self.avtCfg.needType
		local personAvtCfg
		if self.atype==2 then
			local personAvtCfg=achievementVoApi:getPersonAvtCfgById(self.avtId)
			_color=personAvtCfg.color
			_needType=personAvtCfg.needType
		end

		local params={}
		if self.atype==2 then
			table.insert(params,subNeedNum)
		end
		table.insert(params,needNum)
		descStr=getlocal("achievement_component_"..self.atype.."_infoDes_".._needType,params)
	end
	return descStr
end

function achievementInfoDialog:eventHandler(handler,fn,index,cel)
    if fn=="numberOfCellsInTableView" then
    	return self:getCellNum()
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(G_VisibleSizeWidth,270)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local cellW,cellH=G_VisibleSizeWidth,270

        local _state
        local cupIcon
        local avtLevel
        local cjNum
        if self.atype==1 then
        	_state=achievementVoApi:getAvtState(self.atype,self.avtId,index+1)
        	avtLevel=self.avtCfg.addLevel[index+1]
        	cjNum=self.avtCfg.score[index+1]
			cupIcon=achievementVoApi:getAvtShowIcon(self.atype,self.avtId,index+1,nil,nil,_state)
		elseif self.atype==2 then
			if self.avtCfg.num[self.index]==nil then
				self.index=1
			end
			if self.avtCfg.addLevel[self.index] and self.avtCfg.addLevel[self.index][self.subIndex]==nil then
				self.subIndex=1
				self.index=self.index+1
			end
			_state=achievementVoApi:getAvtState(self.atype,self.avtId,self.index,self.subIndex)
			avtLevel=self.avtCfg.addLevel[self.index][self.subIndex]
			cjNum=self.avtCfg.score[self.index][self.subIndex]
			cupIcon=achievementVoApi:getAvtShowIcon(self.atype,self.avtId,self.index,self.subIndex,nil,_state)
		end
		local cellBg=LuaCCScale9Sprite:createWithSpriteFrameName("avt_infoBg.png",CCRect(79, 43, 1, 1),function()end)
        cellBg:setContentSize(CCSizeMake(cellW-20,cellH-60))
        cellBg:setPosition(cellW/2,cellH/2)
        cell:addChild(cellBg)
		local personAvts=achievementVoApi:getPersonAvtData()
		local ownNum=0
		local needNum=0
		local subNeedNum=nil
		local reward=nil
		if self.atype==1 then
			if personAvts.uinfo and personAvts.uinfo[self.avtId] then
				ownNum=personAvts.uinfo[self.avtId]
			end
			needNum=self.avtCfg.needNum[index+1]
			reward=self.avtCfg.reward[index+1]
		elseif self.atype==2 then
			local serverAvts=achievementVoApi:getServerAvtData()
			if serverAvts[self.avtId] and serverAvts[self.avtId][self.index] then
				ownNum=serverAvts[self.avtId][self.index]
			end
			needNum=self.avtCfg.num[self.index][self.subIndex]
			local personAvtCfg=achievementVoApi:getPersonAvtCfgById(self.avtId)
			subNeedNum=personAvtCfg.needNum[self.index]
			reward=self.avtCfg.reward[self.index][self.subIndex]
		end
        
		local _posX=0
		if cupIcon then
			cupIcon:setAnchorPoint(ccp(0,0.5))
			cupIcon:setPosition(0,cellBg:getContentSize().height/2)
			cellBg:addChild(cupIcon,2)

			local stateStr,fontSize=getlocal("superEquip_noHad"),G_t14
			if _state==2 then
				local _getTime=0
				if self.atype==1 then
					_getTime=achievementVoApi:getActivateTimeById(self.atype,self.avtId,index+1)
				elseif self.atype==2 then
					_getTime=achievementVoApi:getActivateTimeById(self.atype,self.avtId,self.index,self.subIndex)
				end
				stateStr,fontSize=getlocal("achievement_getTime",{G_getDateStr(_getTime,true,true)}),G_t6
			elseif _state==1 then
				stateStr,fontSize=getlocal("achievement_isActivate"),G_t13
			end
			local stateLb=GetTTFLabelWrap(stateStr,fontSize,CCSizeMake(cupIcon:getContentSize().width-5,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
			stateLb:setPosition(cupIcon:getContentSize().width/2,25)
			cupIcon:addChild(stateLb)
			if _state==1 then
				if self.canActivateTb==nil then
					self.canActivateTb={}
				end
				table.insert(self.canActivateTb,{cupIcon,reward})
				if self.button then
					self.button:setEnabled(true)
				end
			end

			_posX=cupIcon:getPositionX()+cupIcon:getContentSize().width+10
			if self.selectIdx and self.selectIdx==(index+1) then --跳转选中的成就id
				local selectSp=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_select3.png",CCRect(40, 40, 2, 2),function ()end)
				selectSp:setContentSize(CCSizeMake(cupIcon:getContentSize().width+12,cupIcon:getContentSize().height+12))
				selectSp:setPosition(cupIcon:getPositionX()+cupIcon:getContentSize().width/2,cupIcon:getPositionY())
				cellBg:addChild(selectSp,3)
				local acArr=CCArray:create()
	         	local fadeOut=CCFadeOut:create(0.5)
	            local fadeIn=CCFadeIn:create(0.5)
	            acArr:addObject(fadeOut)
	            acArr:addObject(fadeIn)
	            acArr:addObject(CCDelayTime:create(0.2))
	            local seq=CCSequence:create(acArr)
	            selectSp:runAction(CCRepeatForever:create(seq))
			end
		end

		local descStr=self:getDesc(needNum,subNeedNum)
		if descStr then
			local descLb=GetTTFLabelWrap(descStr,G_getLS(22,16),CCSizeMake(cellBg:getContentSize().width-_posX-80,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
			descLb:setAnchorPoint(ccp(0,0.5))
			descLb:setPosition(_posX,cellBg:getContentSize().height-30)
			cellBg:addChild(descLb)

			local percentSize = G_t13
			if ownNum < needNum then
				percentSize = G_t12
			end
			local percentLb = GetTTFLabel(getlocal("schedule_count",{ownNum,needNum}),percentSize)
			percentLb:setAnchorPoint(ccp(0,0.5))
			percentLb:setPosition(_posX,cellBg:getContentSize().height-75)
			cellBg:addChild(percentLb)

			if base.armyUniformSwitch==1 then
				G_addLb(cellBg, ccp(_posX+G_getW(percentLb)+10, cellBg:getContentSize().height-75), getlocal("achievement_lb1", {cjNum}), G_getLS(20,14), {anchorCcp=ccp(0,0.5), fColor=G_ColorEquipBlue})
			end
		end

		if reward then
			local iconShowSize=70
			local iconSpaceX=20
			local iconPosY=iconShowSize/2+10
			local rewardTb=FormatItem(reward)

			if avtLevel then
				local avtLevelItem={
					num=1,
					pic="avt_lvIcon.png",
					name=getlocal("achievement_level_propName",{avtLevel}),
					desc="achievement_level_propDesc",
					iconbg = "iconBg_blue.png"
				}
				table.insert(rewardTb,1,avtLevelItem)
			end
			local rewardLb=GetTTFLabel(getlocal("donateReward"),G_t5)
			rewardLb:setAnchorPoint(ccp(0,0))
			rewardLb:setPosition(_posX,iconPosY+iconShowSize/2+10)
			cellBg:addChild(rewardLb)
			for k, v in pairs(rewardTb) do
				local icon,scale=G_getItemIcon(v,100,true,self.layerNum)
				icon:setTouchPriority(-(self.layerNum-1)*20-2)
                scale=iconShowSize/icon:getContentSize().width
                icon:setScale(scale)
                icon:setPosition(_posX+iconShowSize/2+(k-1)*(iconShowSize+iconSpaceX),iconPosY)
                cellBg:addChild(icon)
                local numLb
                if v.key==nil and avtLevel then
                	numLb=GetTTFLabel("+"..avtLevel,G_t5,true)
                else
                	numLb=GetTTFLabel("x"..FormatNumber(v.num),G_t5,true)
                end
		        numLb:setAnchorPoint(ccp(1,0))
		        numLb:setScale(1/scale)
		        numLb:setPosition(ccp(icon:getContentSize().width-3,0))
		        icon:addChild(numLb,2)
			end
		end
		if _state==2 then
			local stateSp=CCSprite:createWithSpriteFrameName("avt_finished.png")
			stateSp:setAnchorPoint(ccp(1,1))
			stateSp:setPosition(cellBg:getContentSize().width,cellBg:getContentSize().height-25)
			cellBg:addChild(stateSp)
			local label=GetTTFLabel(getlocal("achievement_achieved"), G_t6)
			label:setAnchorPoint(ccp(1,0.5))
			label:setPosition(stateSp:getContentSize().width-20,stateSp:getContentSize().height/2)
			stateSp:addChild(label)
		end
		local function onBtnHandler(tag,obj)
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if _state==2 then
            	--以下跳转逻辑舰队暂时用不到
            	-- print("cjl ---------->>> 跳转到活动")
        		-- activityAndNoteDialog:closeAllDialog() --关闭所有面板
          --   	if acYdczVoApi then
          --   		jump_judgment("ydcz")
          --   	end
            else
            	G_goToDialog2New(self.avtCfg.type,4,true)
            end
        end
        -- if (self.atype==1 and (_state~=2 or (_state==2 and activityVoApi:isStart(activityVoApi:getActivityVo("ydcz"))==true and acYdczVoApi and acYdczVoApi:isUnlockAvt(self.avtId,index+1)==true))) or (self.atype==2 and _state~=2) then
	    if _state~=2 then--舰队暂时没有活动，用不到上面的逻辑
	        local button=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onBtnHandler,nil,getlocal("achievement_goto"),G_t8)
	        button:setAnchorPoint(ccp(1,0))
	        local menu=CCMenu:createWithItem(button)
	        menu:setTouchPriority(-(self.layerNum-1)*20-2)
	        menu:setPosition(cellBg:getContentSize().width-10,15)
	        cellBg:addChild(menu)
        end
        if index>0 then
        	local arrowSp=CCSprite:createWithSpriteFrameName("avt_arrow2.png")
        	arrowSp:setRotation(90)
        	arrowSp:setPosition(cellBg:getContentSize().width/2+55,cellBg:getContentSize().height+arrowSp:getContentSize().height/2+5)
        	cellBg:addChild(arrowSp,10)
        end
        if cupIcon and self.atype==2 and _state==2 then
        	local _index, _subIndex = self.index, self.subIndex
        	local checkBox
        	local isSelected = false--是否已被选择显示
        	local _,indexTb=achievementVoApi:getSelectCup(nil,self.atype,self.avtId)
		    if indexTb then
		    	if _index==indexTb[1] and _subIndex==indexTb[2] then
		    		isSelected = true
		    	end
		    end
		    if isSelected == true then
                checkBox=CCSprite:createWithSpriteFrameName("LegionCheckBtn.png")
		    else
			    local function operateHandler()
			    	if G_checkClickEnable()==false then
			            do return end
			        else
			            base.setWaitTime=G_getCurDeviceMillTime()
			        end
			        PlayEffect(audioCfg.mouseClick)

			    	achievementVoApi:socketAchievementCup(2,self.avtId,self.atype,{_index,_subIndex},function()
			    		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("achievement_cup_replace_tip"),30)
	    				self:reloadData()
	    			end)
			    end
			    checkBox=LuaCCSprite:createWithSpriteFrameName("LegionCheckBtnUn.png",operateHandler)
			    checkBox:setTouchPriority(-(self.layerNum-1)*20-2)
			end
		    checkBox:setScale(0.6)
		    checkBox:setPosition(cupIcon:getContentSize().width-checkBox:getContentSize().width*checkBox:getScale()/2-10,checkBox:getContentSize().height*checkBox:getScale()/2+75)
		    cupIcon:addChild(checkBox)
        end
        if self.atype==2 then
        	self.subIndex=self.subIndex+1
        end
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded" then
    end
end

function achievementInfoDialog:dispose()
	self.atype=nil
	self.avtId=nil
	self.avtCfg=nil
	self.subIndex=nil
	self.index=nil
	self.cellNum=nil
	self.button=nil
	self.tv=nil
	self.parent=nil
	self.selectIdx=nil
	self.canActivateTb = nil
end
