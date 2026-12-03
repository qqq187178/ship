gameSettingsDialog=commonDialog:new()

function gameSettingsDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
	self.btnTab={}
	-- self.switchTab={}
	self.pushTb={}
	self.pushNameTb={}
	self.settingTb={}
    self.pushBtn={}
    self.switchLabelTb={}
    self.sliderTb = {}
    self.volumeTb = {}
    require "luascript/script/game/gamemodel/push/pushController"
    G_ap("boatImage/newUI2/newUI_build")
    return nc
end


--设置对话框里的tableView
function gameSettingsDialog:initTableView()
	self.pushTb,self.pushNameTb=pushController:getAllPushModules()
	-- 读取游戏设置
	if G_GameSettings~=nil then
		for k,v in pairs(G_GameSettings) do
			-- 判断夜景功能开关
			if v=="gameSettings_showNightScene" and base.nightSceneSwitch~=1 then
			elseif v == "gameSettings_hideBuildNameWhenMove" and G_isArab() == false then
			elseif v == "gameSettings_showWorldCup" and base.worldCupSwitch == 0 then
			elseif v == "gameSettings_playYearNewMusic" and base.yearNewMusicSwitch ~= 1 then
			else
				table.insert(self.settingTb,v)
			end
		end
	end

	self.panelLineBg:setVisible(false)
	self.resetVolume = false
	
    local function callBack(...)
		return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-20,self.bgLayer:getContentSize().height-110),nil)
    self.bgLayer:setTouchPriority(-61)
    self.tv:setTableViewTouchPriority(-63)
    self.tv:setPosition(ccp(10,20))
    self.bgLayer:addChild(self.tv,2)
    self.tv:setMaxDisToBottomOrTop(30)
end


function gameSettingsDialog:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		local num=#self.pushTb+#self.settingTb
		return num	
	elseif fn=="tableCellSizeForIndex" then
		local tmpSize
		if idx==0 or idx==#self.pushTb then
			tmpSize=CCSizeMake(400,136)
		else
			tmpSize=CCSizeMake(400,84)
		end
		return  tmpSize
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()
		
		if idx==0 or idx==#self.pushTb then
			local subTitleStr=""
			if idx==0 then
				subTitleStr="subTitile1"
			else
				subTitleStr="subTitile2"
			end
			local subTitleSprie=CCSprite:createWithSpriteFrameName("new_build_bkg4.png")
			subTitleSprie:ignoreAnchorPointForPosition(false)
		    subTitleSprie:setAnchorPoint(ccp(0.5,0))
		    subTitleSprie:setPosition(ccp(self.bgLayer:getContentSize().width/2-10,84))
		    cell:addChild(subTitleSprie,1)
			
		    local subTitleLabel=GetTTFLabel(getlocal(subTitleStr),G_getLS(22,18))
			subTitleLabel:setAnchorPoint(ccp(0.5,0.5))
		    subTitleLabel:setPosition(subTitleSprie:getContentSize().width/2,subTitleSprie:getContentSize().height/2+2)
		    subTitleSprie:addChild(subTitleLabel,2)
		end
		
		local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png",CCRect(9, 9, 2, 2),function()end)
		backSprie:ignoreAnchorPointForPosition(false)
		backSprie:setIsSallow(false)
		backSprie:setTouchPriority(-62)
	    backSprie:setAnchorPoint(ccp(0.5,0))
	    backSprie:setContentSize(CCSizeMake(622, 80))
	    backSprie:setPosition(ccp(self.bgLayer:getContentSize().width/2-10,2))
	    cell:addChild(backSprie,1)
		
		local settingStrTab
		local isPush
		local isSetVolume = false --是否是改变声音的大小
		local index
		if(idx<#self.pushTb)then
			isPush=true
			index=idx+1
			if(pushController:checkPushServiceVersion()==1)then
				settingStrTab=Split(self.pushTb[index],"_")[2]
			else
				settingStrTab="pushSettings_"..self.pushNameTb[index]
			end
		else
			isPush=false
			index=idx+1-#self.pushTb
			settingStrTab=Split(self.settingTb[index],"_")[2]
			if self.settingTb[index] == "gameSettings_musicSetting" or self.settingTb[index] == "gameSettings_effectSetting" then
				isSetVolume = true
			end
		end
	    

	    if isSetVolume == true then
	    	local itemLabel=GetTTFLabelWrap(getlocal(settingStrTab),G_t6,CCSizeMake(120,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
			itemLabel:setAnchorPoint(ccp(0,0.5))
		    itemLabel:setPosition(ccp(10,backSprie:getContentSize().height/2))
		    backSprie:addChild(itemLabel,2)


			local settingsKey=self.settingTb[index]
			local volumeValue = 100
			local keyValue = CCUserDefault:sharedUserDefault():getIntegerForKey(settingsKey)
			if keyValue >= 100 then
				volumeValue = keyValue - 100
			elseif keyValue == 2 then--如果原来声音关闭（1），那音量就是0；如果原来声音打开(2)或没有设置过，那音量就是1；
				volumeValue = 100
			elseif keyValue == 1 then
			    volumeValue = 0 
			end

			if self.volumeTb == nil then
				self.volumeTb = {}
			end

			self.volumeTb[settingsKey] = {volumeValue,0}--{当前音量值,音量值是否发生了改变}

	    	local bgSp = CCSprite:createWithSpriteFrameName("newUI_numBkg.png")
		    bgSp:setAnchorPoint(ccp(0.5,0.5))
		    bgSp:setPosition(backSprie:getContentSize().width-425,backSprie:getContentSize().height/2)
		    bgSp:setScaleX(0.7)
		    backSprie:addChild(bgSp)

	    	--音量百分比
	    	local volumeLb=GetTTFLabel(" ",20)
	    	volumeLb:setAnchorPoint(ccp(0.5,0.5))
			volumeLb:setPosition(backSprie:getContentSize().width-425,backSprie:getContentSize().height/2)
			backSprie:addChild(volumeLb)

			-- 鸿蒙特殊处理
			local function saveVolumeToLocal()
				if G_checkShow3kModeBtn() == true then
					if self.volumeTb then
						for k,v in pairs(self.volumeTb) do
							if v and v[2] == 1 then
								CCUserDefault:sharedUserDefault():setIntegerForKey(k,v[1] + 100)
								CCUserDefault:sharedUserDefault():flush()
								self.volumeTb[k][2] = 0
							end
						end
					end
				end
			end

			local function sliderTouch(handler,object)
                if self.sliderTb then
				    for k,v in pairs(self.sliderTb) do
				  	    if v and v[3] and v[3] == object then
				  	    	local count = math.floor(object:getValue())

				  	    	local volumeLb = tolua.cast(v[4],"CCLabelTTF")
	                        if volumeLb then
							    volumeLb:setString(count.."%")
							end
							local index = k - #self.pushTb
				  	    	local settingsKey=self.settingTb[index]
				  	    	-- print("~~~~~settingsKey: ", settingsKey,count)
				  	    	
				  	    	if settingsKey == "gameSettings_musicSetting" then
				  	    		local oldVolum = self.volumeTb[settingsKey][1]
				  	    		self.volumeTb[settingsKey] = {count,1}
                                SimpleAudioEngine:sharedEngine():setBackgroundMusicVolume(count/100)
                                if oldVolum == 0 and count > 0 then
                                    PlayBackGroundEffectJust(audioCfg.backGround)
                                elseif oldVolum > 0 and count == 0 then
                                	StopBackGroundMusic()
                                end
				  	    	elseif settingsKey == "gameSettings_effectSetting" then
				  	    		self.volumeTb[settingsKey] = {count,1}
                                SimpleAudioEngine:sharedEngine():setEffectsVolume(count/100)
				  	    	end
				  	    end 
					end
					saveVolumeToLocal()
				end
			end
			local spBg =CCSprite:createWithSpriteFrameName("newUI_proBkg2.png")
			local spPr =CCSprite:createWithSpriteFrameName("newUI_pro2.png")
			local spPr1 =CCSprite:createWithSpriteFrameName("newUI_pro3.png")
			local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch)
			slider:setTouchPriority(-62)
			slider:setIsSallow(true)

			slider:setMinimumValue(0.0)

			slider:setMaximumValue(100.0)

			slider:setValue(volumeValue)
			slider:setPosition(ccp(backSprie:getContentSize().width-195,backSprie:getContentSize().height/2))
			slider:setTag(idx+1)
			backSprie:addChild(slider)
			volumeLb:setString(math.floor(slider:getValue()).."%")


			local function touchAdd(hd,fn,idx)
			  if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
			        PlayEffect(audioCfg.mouseClick,false) 
			        if self.sliderTb and self.sliderTb[idx] and self.sliderTb[idx][3] then
				        local slider = tolua.cast(self.sliderTb[idx][3],"LuaCCControlSlider")
                        if slider then
					        slider:setValue(slider:getValue()+1)
					    end
						saveVolumeToLocal()
				    end
			    end
			end

			local function touchMinus(hd,fn,idx)
			  if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
			        PlayEffect(audioCfg.mouseClick,false)
			        if self.sliderTb and self.sliderTb[idx] and self.sliderTb[idx][3] then
				        local slider = tolua.cast(self.sliderTb[idx][3],"LuaCCControlSlider")
	                    if slider and slider:getValue()-1>0 then
	                    	slider:setValue(slider:getValue()-1)
					    end
						saveVolumeToLocal()
				    end
			  	end
			end

			local addSp=LuaCCSprite:createWithSpriteFrameName("newUI_plusBtn.png",touchAdd)
			addSp:setPosition(ccp(backSprie:getContentSize().width-30,backSprie:getContentSize().height/2))
			backSprie:addChild(addSp)
			addSp:setTag(idx+1)
			addSp:setTouchPriority(-62)

			local minusSp=LuaCCSprite:createWithSpriteFrameName("newUI_minBtn.png",touchMinus)
			minusSp:setPosition(ccp(backSprie:getContentSize().width-360,backSprie:getContentSize().height/2))
			backSprie:addChild(minusSp)
			minusSp:setTag(idx+1)
			minusSp:setTouchPriority(-62)

			if self.sliderTb == nil then
				self.sliderTb = {}
			end
			table.insert(self.sliderTb,idx+1,{addSp,minusSp,slider,volumeLb})

	    else
	    	if settingStrTab == "showWorldCup" then
	    	    if base.worldCupVersion == 4 then
					settingStrTab = "showWorldCup_v5"
		    	end
	    	end
	    	local itemLabel=GetTTFLabelWrap(getlocal(settingStrTab),G_t6,CCSizeMake(400,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
			itemLabel:setAnchorPoint(ccp(0,0.5))
		    itemLabel:setPosition(ccp(10,backSprie:getContentSize().height/2))
		    backSprie:addChild(itemLabel,2)

			local function operateHandler(tag,object)
				PlayEffect(audioCfg.mouseClick,false)

				local switch=self.btnTab[tag]:getSelectedIndex()
				local isPush
				local index
				if(tag>#self.pushTb)then
					isPush=false
					index=tag-#self.pushTb
				else
					isPush=true
					index=tag
				end
				local settingsKey
				if(isPush and pushController:checkPushServiceVersion()==1)then
					settingsKey=self.pushTb[index]
				elseif(isPush==false)then
					settingsKey=self.settingTb[index]
				end

				if settingsKey=="gameSettings_cleanTroops" then
					self.btnTab[tag]:setSelectedIndex(1)
					local zoneId=base.curZoneID
			        local uid=playerVoApi:getUid()
			        for i=1,4 do
			        	local key=zoneId.."@"..uid.."@"..i
			        	CCUserDefault:sharedUserDefault():setStringForKey(key,"")
			        	CCUserDefault:sharedUserDefault():flush()
			        end
			        
					smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("cleanTroops3"),30,nil,true)
					do return end
				end

				if switch==1 then
					-- self.switchTab[tag]:setString(getlocal("open_setting"))
					if isPush==false and self.settingTb[index]=="gameSettings_autoDefence" then -- 打开自动补充防御舰队
						local function gameSettingsCallback(fn,data)
							if base:checkServerData(data)==true then
						        CCUserDefault:sharedUserDefault():setIntegerForKey(settingsKey,2)
						        CCUserDefault:sharedUserDefault():flush()
							end
						end
						local sid="s"..4
						local autoSwitch=1
						socketHelper:gameSettings(sid,autoSwitch,gameSettingsCallback)
					elseif isPush==false and self.settingTb[index]=="gameSettings_showBaseSkin" then -- 打开显示世界基地皮肤
						-- 先复位按钮状态，等数据返回成功之后再设置按钮状态
						-- self.switchTab[tag]:setString(getlocal("close_setting"))
						self.btnTab[tag]:setSelectedIndex(1-switch)
						local function gameSettingsCallback(fn,data)
							if base:checkServerData(data)==true then
								self.btnTab[tag]:setSelectedIndex(switch)
								-- self.switchTab[tag]:setString(getlocal("open_setting"))
						        CCUserDefault:sharedUserDefault():setIntegerForKey(settingsKey,2)
						        CCUserDefault:sharedUserDefault():flush()
						        worldBaseVoApi:showBaseSkin(true)
							end
						end
						local sid="s"..5
						local autoSwitch=1
						socketHelper:gameSettings(sid,autoSwitch,gameSettingsCallback)
					elseif isPush==false and self.settingTb[index]==G_local_showVipForEmail then -- 战报和邮件中显示VIP
						-- 先复位按钮状态，等数据返回成功之后再设置按钮状态
						-- self.switchTab[tag]:setString(getlocal("close_setting"))
						self.btnTab[tag]:setSelectedIndex(1-switch)
						local function gameSettingsCallback(fn,data)
							if base:checkServerData(data)==true then
								self.btnTab[tag]:setSelectedIndex(switch)
								-- self.switchTab[tag]:setString(getlocal("open_setting"))
						        CCUserDefault:sharedUserDefault():setIntegerForKey(settingsKey,2)
						        CCUserDefault:sharedUserDefault():flush()
							end
						end
						local sid="s"..6
						local autoSwitch=1
						socketHelper:gameSettings(sid,autoSwitch,gameSettingsCallback)
					else
						if(settingsKey)then
					        CCUserDefault:sharedUserDefault():setIntegerForKey(settingsKey,2)
					        CCUserDefault:sharedUserDefault():flush()
					    end
				        if(isPush)then
				        	if(pushController:checkPushServiceVersion()~=1)then
					        	pushController:openModule(index)
	                        else
	                            if G_NoOpenPush()==false then
	                                self.pushBtn[idx+1]:setSelectedIndex(0)
	                                self.switchLabelTb[idx+1]:setString(getlocal("close_setting"))
	                                local function sureCallBack()

	                                end
	                                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureCallBack,getlocal("dialog_title_prompt"),getlocal("pleaseOpenPush"),nil,self.layerNum+1)
	                                do return end
	                            end
					        end
				        else
				        	--重置主线任务引导时间
				        	if(self.settingTb[index]=="gameSettings_mainTaskGuide")then
				        		mainUI.m_mtRefresh=true
				        	--打开卫星地图
				        	elseif(self.settingTb[index]=="gameSettings_miniMapSetting")then
				        		mainUI:switchMiniMap(true)
				        	--打开主界面科技快捷键显示
				        	elseif(self.settingTb[index]=="gameSettings_showQuickTech")then
				        		mainUI:pushSmallMenu(nil,nil,true) -- 前两个参数无用，第三个参数是标记：是否需要重新排列按钮
				        		mainUI:showOrHideQuicklyBtn()
				        	--打开主界面建筑快捷键显示
				        	elseif(self.settingTb[index]=="gameSettings_showQuickBuild")then
				        		mainUI:pushSmallMenu(nil,nil,true)
				        		mainUI:showOrHideQuicklyBtn()
				        	--打开夜晚效果
				        	elseif(self.settingTb[index]=="gameSettings_showNightScene")then
				        		portScene.showNightFlag = true
				        		-- 刷新远洋中心白天的LED
					            serverWarPersonalVoApi:refreshOceanCenterLED()
				        	--打开拖动场景显示建筑名称的效果
				        	elseif(self.settingTb[index]=="gameSettings_hideBuildNameWhenMove")then 
				        		portScene.showBuildNameWhenMove = true
				        	elseif self.settingTb[index] == "gameSettings_showWorldCup" then
                                if base.worldCupSwitch > 0 then
                                	base.worldCupSwitch = 1--打开显示
                                	mainUI:updateWorldCupShow()
                                	--刷新主基地显示
                  --               	if(buildings.allBuildings)then
			               --              for k,v in pairs(buildings.allBuildings) do
			               --                  if(v:getType()==7)then
			               --                  	local bid = v:getBid()
			               --                      buildings:upgrade(bid,true)--需要换图
			               --                      portScene:removeNightLight(bid)
										        -- portScene:initNightLight(bid,7) -- 添加灯光
			               --                  end
			               --              end
			               --          end
                                end
                            elseif self.settingTb[index] == "gameSettings_playYearNewMusic" then
				        		PlayBackGroundEffectJust(audioCfg.backGround)
				        	end
				        end
					end
				else
					-- self.switchTab[tag]:setString(getlocal("close_setting"))
					if isPush==false and self.settingTb[index]=="gameSettings_autoDefence" then -- 关闭自动补充防御舰队
						local function gameSettingsCallback(fn,data)
							if base:checkServerData(data)==true then
						        CCUserDefault:sharedUserDefault():setIntegerForKey(settingsKey,1)
						        CCUserDefault:sharedUserDefault():flush()
							end
						end
						local sid="s"..4
						local autoSwitch=0
						socketHelper:gameSettings(sid,autoSwitch,gameSettingsCallback)
					elseif isPush==false and self.settingTb[index]=="gameSettings_showBaseSkin" then -- 关闭显示世界基地皮肤
						-- 先复位按钮状态，等数据返回成功之后再设置按钮状态
						-- self.switchTab[tag]:setString(getlocal("open_setting"))
						self.btnTab[tag]:setSelectedIndex(1-switch)
						local function sureCallBack()
							local function gameSettingsCallback(fn,data)
								if base:checkServerData(data)==true then
									self.btnTab[tag]:setSelectedIndex(switch)
									-- self.switchTab[tag]:setString(getlocal("close_setting"))
							        CCUserDefault:sharedUserDefault():setIntegerForKey(settingsKey,1)
							        CCUserDefault:sharedUserDefault():flush()
							        worldBaseVoApi:hideBaseSkin(true)
								end
							end
							local sid="s"..5
							local autoSwitch=0
							socketHelper:gameSettings(sid,autoSwitch,gameSettingsCallback)
						end
						smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureCallBack,getlocal("dialog_title_prompt"),getlocal("gamesetting_skin_prompt"),nil,self.layerNum+1)
					elseif isPush==false and self.settingTb[index]==G_local_showVipForEmail then -- 战报和邮件中显示VIP显示
						-- 先复位按钮状态，等数据返回成功之后再设置按钮状态
						-- self.switchTab[tag]:setString(getlocal("open_setting"))
						self.btnTab[tag]:setSelectedIndex(1-switch)
						local function sureCallBack()
							local function gameSettingsCallback(fn,data)
								if base:checkServerData(data)==true then
									self.btnTab[tag]:setSelectedIndex(switch)
									-- self.switchTab[tag]:setString(getlocal("close_setting"))
							        CCUserDefault:sharedUserDefault():setIntegerForKey(settingsKey,1)
							        CCUserDefault:sharedUserDefault():flush()
								end
							end
							local sid="s"..6
							local autoSwitch=0
							socketHelper:gameSettings(sid,autoSwitch,gameSettingsCallback)
						end
						smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureCallBack,getlocal("dialog_title_prompt"),getlocal("gamesetting_showVipForEmail_prompt"),nil,self.layerNum+1)
					else
						if(settingsKey)then
					        CCUserDefault:sharedUserDefault():setIntegerForKey(settingsKey,1)
					        CCUserDefault:sharedUserDefault():flush()
					    end
				        if(isPush)then
				        	if(pushController:checkPushServiceVersion()==1)then
				        		if(self.pushTb[index]=="gameSettings_jobDown")then
									deviceHelper:removeAllPushByTag(G_BuildUpgradeTag)
									deviceHelper:removeAllPushByTag(G_TechUpgradeTag)
									deviceHelper:removeAllPushByTag(G_TankProduceTag)
									deviceHelper:removeAllPushByTag(G_TankUpgradeTag)
									deviceHelper:removeAllPushByTag(G_ItemProduceTag)
								elseif(self.pushTb[index]=="gameSettings_energyFull")then
									deviceHelper:removeAllPushByTag(G_EnergyFullTag)
								elseif(self.pushTb[index]=="gameSettings_pushWhole")then
									deviceHelper:removeAllPushByTag(G_timeTag)
									deviceHelper:removeAllPushByTag(G_timeTag2)
								elseif(self.pushTb[index]=="gameSettings_pushBoatRace")then
									deviceHelper:removeAllPushByTag(G_boatRaceStartTag1)
									deviceHelper:removeAllPushByTag(G_boatRaceStartTag2)
								end
				        	else
				        		pushController:closeModule(index)
				        	end
				        else
				        	if(self.settingTb[index]=="gameSettings_musicSetting")then --关闭背景音乐
				        		SimpleAudioEngine:sharedEngine():stopBackgroundMusic(true)
				        	elseif(self.settingTb[index]=="gameSettings_mainTaskGuide")then --重置主线任务引导时间
				        		mainUI.m_mtRefresh=true
				        	elseif(self.settingTb[index]=="gameSettings_miniMapSetting")then		--关闭卫星地图
				        		mainUI:switchMiniMap(false)
				        	elseif(self.settingTb[index]=="gameSettings_showQuickTech")then  --关闭主界面科技快捷键显示
				        		local resetFlag = nil
				        		if base.newMainUi==1 then
				        			resetFlag = true
				        		end
				        		mainUI:pushSmallMenu(nil,nil,resetFlag)
				        		mainUI:showOrHideQuicklyBtn()
				        	elseif(self.settingTb[index]=="gameSettings_showQuickBuild")then  --关闭主界面建筑快捷键显示
				        		local resetFlag = nil
				        		if base.newMainUi==1 then
				        			resetFlag = true
				        		end
				        		mainUI:pushSmallMenu(nil,nil,resetFlag)
				        		mainUI:showOrHideQuicklyBtn()
				        	elseif(self.settingTb[index]=="gameSettings_showNightScene")then --关闭夜晚效果
				        		portScene.showNightFlag = false
				        		-- 显示远洋中心白天的LED
					            serverWarPersonalVoApi:refreshOceanCenterLED()
				        	elseif(self.settingTb[index]=="gameSettings_hideBuildNameWhenMove")then --关闭拖动场景显示建筑名称的效果
				        		portScene.showBuildNameWhenMove = false
				        	elseif self.settingTb[index] == "gameSettings_showWorldCup" then
                                if base.worldCupSwitch > 0 then
                                	base.worldCupSwitch = 2--关闭显示
                                	mainUI:updateWorldCupShow()
                                	--刷新主基地显示
                  --               	if(buildings.allBuildings)then
			               --              for k,v in pairs(buildings.allBuildings) do
			               --                  if(v:getType()==7)then
			               --                  	local bid = v:getBid()
			               --                      buildings:upgrade(bid,true)--需要换图
			               --                      portScene:removeNightLight(bid)
										        -- portScene:initNightLight(bid,7) -- 添加灯光
			               --                  end
			               --              end
			               --          end
                                end
                            elseif self.settingTb[index] == "gameSettings_playYearNewMusic" then
				        		PlayBackGroundEffectJust(audioCfg.backGround)
				        	end
				        end
					end
				end
			end

			local settingsKey
			if(isPush and pushController:checkPushServiceVersion()==1)then
				settingsKey=self.pushTb[index]
			elseif(isPush==false)then
				settingsKey=self.settingTb[index]
			end
		    if settingsKey then
	            if  CCUserDefault:sharedUserDefault():getIntegerForKey(settingsKey)==0 then
	                CCUserDefault:sharedUserDefault():setIntegerForKey(settingsKey,2)
	                CCUserDefault:sharedUserDefault():flush()
	            end
	            if (isPush and pushController:checkPushServiceVersion()==1) and G_NoOpenPush()==false then
	                CCUserDefault:sharedUserDefault():setIntegerForKey(settingsKey,1)
	                CCUserDefault:sharedUserDefault():flush()
	            end
		    end

			local btnPic1, btnPic2 = "ui2022_setBtn2.png", "ui2022_setBtn1.png"
			local btnScale = 1
			if settingsKey=="gameSettings_cleanTroops" then
				btnPic1, btnPic2 = "newUI_btn4.png", "newUI_btn4.png"
				btnScale = 0.75
			end
			local tabBtn=CCMenu:create()
			local switchSp1 = CCSprite:createWithSpriteFrameName(btnPic1)
	        local switchSp2 = CCSprite:createWithSpriteFrameName(btnPic1)
	        local menuItemSp1 = CCMenuItemSprite:create(switchSp1,switchSp2)
			local switchSp3 = CCSprite:createWithSpriteFrameName(btnPic2)
			local switchSp4 = CCSprite:createWithSpriteFrameName(btnPic2)
			local menuItemSp2 = CCMenuItemSprite:create(switchSp3,switchSp4)
	        local tabBtnItem = CCMenuItemToggle:create(menuItemSp1)
			tabBtnItem:addSubItem(menuItemSp2)
			tabBtnItem:setAnchorPoint(CCPointMake(0,0))
			tabBtnItem:setPosition(0,0)
	        tabBtnItem:registerScriptTapHandler(operateHandler)
			--游戏设置数据
			tabBtnItem:setSelectedIndex(0)
			tabBtnItem:setScale(btnScale)
			
		    -- local switchLabel
		    local openFlag
		    if(isPush)then

		    	if(pushController:checkPushServiceVersion()==1)then
	                openFlag=pushController:checkModule(self.pushTb[index])
		    	else
			    	openFlag=pushController:checkModule(index)
			    end
		    else
		    	if settingsKey and CCUserDefault:sharedUserDefault():getIntegerForKey(settingsKey)==2 then
		    		openFlag=true
		    	else
		    		openFlag=false
		    	end
		    end
			if openFlag then
				-- switchLabel=GetTTFLabel(getlocal("open_setting"),G_t8)
				tabBtnItem:setSelectedIndex(1)
			else
				tabBtnItem:setSelectedIndex(0)
				-- switchLabel=GetTTFLabel(getlocal("close_setting"),G_t10)
			end

			if settingsKey=="gameSettings_cleanTroops" then
				tabBtnItem:setSelectedIndex(1)
				local switchLabel=GetTTFLabel(getlocal("cleanTroops2"),G_t10)
				switchLabel:setPosition(getCenterPoint(tabBtnItem))
				tabBtnItem:addChild(switchLabel,2)
			end
		    
			-- table.insert(self.switchTab,idx+1,switchLabel)
			
	        tabBtn:addChild(tabBtnItem)
	        tabBtnItem:setTag(idx+1)
			table.insert(self.btnTab,idx+1,tabBtnItem)
			tabBtn:setPosition(ccp(backSprie:getContentSize().width-switchSp1:getContentSize().width*btnScale-30,backSprie:getContentSize().height/2-switchSp1:getContentSize().height*btnScale/2))
			tabBtn:setTouchPriority(-62)

	        if isPush then
	            if self.pushBtn and self.pushBtn[idx+1]==nil then
	                self.pushBtn[idx+1]=tabBtnItem
	            end
	            if self.switchLabelTb and self.switchLabelTb[idx+1]==nil then
	                self.switchLabelTb[idx+1]=switchLabel
	            end
	        end
			backSprie:addChild(tabBtn,2)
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

function gameSettingsDialog:dispose()
	if self.volumeTb then
		for k,v in pairs(self.volumeTb) do
			if v and v[2] == 1 then
                CCUserDefault:sharedUserDefault():setIntegerForKey(k,v[1] + 100)
                CCUserDefault:sharedUserDefault():flush()
			end
		end
		self.volumeTb = nil
	end
    base:removeFromNeedRefresh(self) --停止刷新
	self.btnTab=nil
	-- self.switchTab=nil
    self.pushBtn=nil
    self.switchLabelTb=nil
    self.sliderTb = nil
    self=nil
    G_rp("boatImage/newUI2/newUI_build")
end
