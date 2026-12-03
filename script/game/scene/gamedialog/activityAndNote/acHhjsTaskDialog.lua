-- 花花僵尸 任务
acHhjsTaskDialog=commonDialog:new()

function acHhjsTaskDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.layerTb = {}
    nc.cellWidth = G_SW
    nc.cellHeight = 148

    G_ap("public/aczjdz_new")
    return nc
end

function acHhjsTaskDialog:resetTab()

	self.panelLineBg:setVisible(false)

	G_addSp_noPlist(self.bgLayer, "public/acHhjs/acHhjs_taskBg.jpg", ccp(0,G_SH-80), {anchorCcp=ccp(0,1), childNum=0})

    local index=0
    for k,v in pairs(self.allTabs) do
		local  tabBtnItem=v
		if index==0 then
			tabBtnItem:setPosition(G_SW/4+7,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
		else
			tabBtnItem:setPosition(G_SW/4*3-7,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
		end
		if index==self.selectedTabIndex then
		 	tabBtnItem:setEnabled(false)
		end
		index=index+1
    end

    self:tabClick(0)

    base:addNeedRefresh(self)
end

function acHhjsTaskDialog:refreshLayer()
	if self.layerTb[self.oldSelectedTabIndex + 1] then
		self.layerTb[self.oldSelectedTabIndex + 1]:setVisible(false)
		self.layerTb[self.oldSelectedTabIndex + 1]:setPositionX(-999999)
	end
	if self.layerTb[self.selectedTabIndex + 1] then
		self.layerTb[self.selectedTabIndex + 1]:setPositionX(0)
		self.layerTb[self.selectedTabIndex + 1]:setVisible(true)
	end
end

function acHhjsTaskDialog:showContent()
	local tabIdx = self.selectedTabIndex + 1
	if self.layerTb[tabIdx] == nil then
		local function initContent()
			local layer = CCLayer:create()
			layer:setPosition(0,0)
			self.bgLayer:addChild(layer)
			self.layerTb[tabIdx] = layer

			local taskDataTb = acHhjsVoApi:getTaskShowList(tabIdx)
			local tvNum = #taskDataTb

		 	local tv

		 	local function refreshTv(flag)
				if flag == true then
					taskDataTb = acHhjsVoApi:getTaskShowList(tabIdx)
					tvNum = #taskDataTb
				end
				if tv then
					local recordPoint=tv:getRecordPoint()
				    tv:reloadData()
				    tv:recoverToRecordPoint(recordPoint)
				end
			end

            local function showTvCallBack(handler,fn,idx,cel)
                if fn=="numberOfCellsInTableView" then
                    return tvNum
                elseif fn=="tableCellSizeForIndex" then
                    return CCSizeMake(self.cellWidth,self.cellHeight)
                elseif fn=="tableCellAtIndex" then
                    local cell=CCTableViewCell:new()
                    cell:autorelease()

					local cellIdx = idx + 1
					local taskType = tabIdx
					local cellData = taskDataTb[cellIdx]

					if cellData then

						local bkg = LuaCCScale9Sprite:createWithSpriteFrameName("bagItemBg2.png",CCRect(285, 100, 10, 5),function()end)
				        bkg:setContentSize(CCSizeMake(self.cellWidth-18, self.cellHeight-8))
				        bkg:setPosition(self.cellWidth/2, self.cellHeight/2)
				        cell:addChild(bkg)
				        G_addSp(bkg, ccp(G_getW(bkg),0), "bagItemBg3.png", {anchorCcp=ccp(1,0)})
				        G_addSp(bkg, ccp(3,G_getH(bkg)-3), "aczjdz_new_titleBg.png", {anchorCcp=ccp(0,1)})

				        local bgWidth = bkg:getContentSize().width
				        local bgHeight = bkg:getContentSize().height

				        G_addWrapLb(bkg, ccp(25, G_getH(bkg)-19), acHhjsVoApi:getTaskDescStr(taskType,cellData.index), G_getLS(20, 16), 550, {anchorCcp = ccp(0, 0.5), fColor = G_ColorWhite, lbType = "left", lbTypeV = "center"})

				        local rwdTb = FormatItem(cellData.r,nil,true)
				        local posXTb = G_getIconSequencePosx(1,90,25,#rwdTb)
				        local posY = 50
				        for k, v in pairs(rwdTb) do
				            local itemIconSp,itemIconScale = G_addItem(bkg, self.layerNum, ccp(posXTb[k],posY), 80, v, {anchorCcp=ccp(0,0.5),touchNum=3,isShowNum=true})
				        end

				        local taskStatus = acHhjsVoApi:getTaskStatus(taskType,cellData.index)
				        local function clickHandler()
				        	if self and tv and tv:getScrollEnable()==true and tv:getIsScrolled()==false then
								if G_checkClickEnable()==false then
									do return end
								else
									base.setWaitTime=G_getCurDeviceMillTime()
								end
								PlayEffect(audioCfg.mouseClick)
					        	if taskStatus == 2 then
					        		local function rewardCallBack()
					        			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("receivereward_received_success"),28)
										refreshTv(true)
					        		end
					        		acHhjsVoApi:requestTaskReward(rewardCallBack,taskType,cellData.index)
					        	elseif taskStatus == 0 then
					        		self:close()
					        	end
					        end
				        end
				        local btnStr = getlocal("activity_heartOfIron_goto")
				        local pic1,pic2 = "newUI_btn5.png", "newUI_btn5.png"
				        if taskStatus == 2 then
				        	pic1,pic2 = "newUI_btn4.png", "newUI_btn4.png"
				        	btnStr = getlocal("daily_scene_get")
				        elseif taskStatus == 1 then
				        	btnStr = getlocal("activity_hadReward")
				        end
				        local btnItem = G_addBtn(bkg, self.layerNum, ccp(bgWidth-100,(bgHeight-45)/2), btnStr, pic1, pic2, clickHandler, {touchNum=3,anchorCcp=ccp(0.5,0.5),childNum=1})
				        if taskStatus == 1 then
				        	btnItem:setEnabled(false)
				        end
					end
                    
                    return cell
                elseif fn=="ccTouchBegan" then
                    return true
                elseif fn=="ccTouchMoved" then
                elseif fn=="ccTouchEnded"  then
                end
            end

		    local hd= LuaEventHandler:createHandler(showTvCallBack)
		 	tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth,self.bgLayer:getContentSize().height-420-(tabIdx==1 and 70 or 0)),nil)
		    layer:setTouchPriority(-(self.layerNum-1)*20-1)
		    tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
		    tv:setPosition(ccp(0, tabIdx==1 and 70 or 0))
		    layer:addChild(tv)
		    tv:setMaxDisToBottomOrTop(50)

		    if tabIdx == 1 then
			    G_addLb(layer, ccp(G_SW*0.5, 35), getlocal("killRace_reward_daily_prompt"), G_getLS(22,18), {fColor=G_weakWarningColor, anchorCcp=ccp(0.5,0.5), childNum=3})
			end

			self:refreshLayer()
		end
	    initContent()
	else
		self:refreshLayer()
	end
end

--设置对话框里的tableView
function acHhjsTaskDialog:initTableView()
end

function acHhjsTaskDialog:tick()
	if self:checkCanRefresh() then
		for k,v in pairs(self.allTabs) do
			self:setNewIconTipVisibleByIdx(acHhjsVoApi:checkTaskCanReward(k),k)
	    end
	end
end

--点击tab页签 idx:索引
function acHhjsTaskDialog:tabClick(idx)
    PlayEffect(audioCfg.mouseClick)
    for k,v in pairs(self.allTabs) do
		if v:getTag()==idx then
			v:setEnabled(false)
			self.selectedTabIndex=idx
            self:showContent()
		else
			v:setEnabled(true)
		end
    end
end


function acHhjsTaskDialog:dispose()
	base:removeFromNeedRefresh(self)
	self.bgLayer = nil
	self=nil
	G_rp("public/aczjdz_new")
end





