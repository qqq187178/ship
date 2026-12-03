expeditionReportDialogNew=commonDialog:new()

function expeditionReportDialogNew:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
	
	self.normalHeight=120
	self.tvHeight=nil
	self.canClick=false
	self.mailClick=0
	self.noEmailLabel=nil
	
    self.bgLayer=nil
    self.layerNum=nil

	G_ap("public/defenceEnemy/defenceEnemyImage")
	
    return nc
end

--设置对话框里的tableView
function expeditionReportDialogNew:initTableView()
	self.tvWidth=G_SW-20
	self.tvHeight=G_SH - 100

	if self.panelLineBg then
		self.panelLineBg:setOpacity(0)
	end

	self.tvBg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, 0), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW, G_SH - 80), {anchorCcp=ccp(0.5, 0), opacity=0} )
	
	self.noEmailLabel=GetTTFLabel(getlocal("alliance_war_no_record"),G_t5)
	self.noEmailLabel:setPosition(getCenterPoint(self.tvBg))
	self.tvBg:addChild(self.noEmailLabel,2)
	self.noEmailLabel:setVisible(false)

	local flag=expeditionVoApi:getFlag()
	if flag==-1 then
		local function expeditionGetlogHandler(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
            	if sData.data and sData.data.expeditionlog then
            		expeditionVoApi:deleteAll()
	        		expeditionVoApi:addReport(sData.data.expeditionlog)
		        	self:initTv()
		            if expeditionVoApi:getNum()==0 and self.noEmailLabel then
						self.noEmailLabel:setVisible(true)
					end
					expeditionVoApi:setFlag(1)
				end
	        end
	    end
	    socketHelper:expeditionGetlog(expeditionGetlogHandler)
	else
		self:initTv()
		if expeditionVoApi:getNum()==0 and self.noEmailLabel then
			self.noEmailLabel:setVisible(true)
		end
	end

end

function expeditionReportDialogNew:initTv()
	local function callBack(...)
    	return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
 	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.tvWidth,self.tvHeight),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp((G_VisibleSizeWidth-self.tvWidth)/2, 10))
    self.bgLayer:addChild(self.tv,2)
    self.tv:setMaxDisToBottomOrTop(self.normalHeight)
end


--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function expeditionReportDialogNew:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		local num=expeditionVoApi:getNum()
		return num
	elseif fn=="tableCellSizeForIndex" then
		local tmpSize
		tmpSize=CCSizeMake(self.tvWidth, 135)
		return  tmpSize
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()
		
		local rect = CCRect(0, 0, 50, 50)
		local capInSet = CCRect(20, 20, 10, 10)
		local capInSetNew=CCRect(20, 20, 10, 10)
		local function cellClick(hd,fn,idx)
			return self:cellClick(idx)
		end


		local cellHeight = 135
		local list=expeditionVoApi:getReportList()
		local reportVo=list[idx+1] or {}
		local time=reportVo.time
		local enemyName=reportVo.enemyName
		local enemyLevel=reportVo.enemyLevel
		local place=reportVo.place
		local isVictory=reportVo.isVictory
		local isAttacker=reportVo.type

		-- 背景
		local backSprie = G_addScale9Sp(cell, ccp(0, cellHeight), "acDE_cellBkg.png", CCRect(15, 15, 1, 1), CCSizeMake(self.tvWidth, cellHeight - 5), {anchorCcp=ccp(0, 1), childNum=1, touchNum=2, layerNum=self.layerNum, tag=idx, callFun=cellClick})

		local bgWidth=G_getW(backSprie)
		local bgHeight=G_getH(backSprie)

		-- 标题背景
		local resultStr = getlocal("fight_defeated")
		local lbColor = G_ColorRed
		local titleBgStr = "acDE_myTroops_titleBg.png"
		if isVictory==1 then
			resultStr = getlocal("fight_win")
			lbColor = G_ColorGreenNew
			-- titleBgStr = "acDE_otherTroops_titleBg.png"
		end
		local titleBg = G_addSp(backSprie, ccp(0, bgHeight), titleBgStr, {anchorCcp=ccp(0, 1), childNum=1})
		-- 第几关文字
		local placeLb = G_addLb(titleBg, ccp(20, G_getH(titleBg)/2), getlocal("xxl_fight_title", {place}), G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
		-- 胜利或者失败文字
		G_addLb(titleBg, ccp(placeLb:getPositionX() + G_getW(placeLb) + 20, G_getH(titleBg)/2), resultStr, G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1, fColor=lbColor})

		-- 时间
		local timeStr=G_getDataTimeStr(time)
		local timeLabel = G_addLb(titleBg, ccp(bgWidth - 20, G_getH(titleBg)/2), timeStr, G_getLS(20, 18), {anchorCcp=ccp(1, 0.5), childNum=1})
		
		-- 驻守NPC名字
		local holdLabel = G_addLb(backSprie, ccp(20, 50), getlocal("expeditionHold"), G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
		local nameStr = "【"..enemyName.."】"..G_LV()..enemyLevel
		local nameLabel = G_addWrapLb(backSprie, ccp(holdLabel:getPositionX() + G_getW(holdLabel), holdLabel:getPositionY()), nameStr, G_getLS(20,18), 480, {anchorCcp=ccp(0, 0.5), fColor=G_ColorGreen, lbType="left"})

		-- 胜利或失败标志
		local function showBattle()
			if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
			if battleScene.isBattleing==true then
				do return end
			end
            
            local function gotoBattle(newReportVo)
				if newReportVo.report==nil or SizeOfTable(newReportVo.report)==0 then
					smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("fight_content_result_no_play"),true,self.layerNum+1)
				else
					local isAttacker=false
					if newReportVo.type==1 then
						isAttacker=true
					end
					local data={data=newReportVo,isAttacker=isAttacker,isReport=true}
					battleScene:initData(data)
				end
			end

			if reportVo.reportFlag and reportVo.reportFlag == 1 then
				gotoBattle(reportVo)
			else
                expeditionVoApi:getReportContent(reportVo.rid,gotoBattle)
			end
		end
		local resultSp
		local scale=1
		if isVictory==1 then
			resultSp=LuaCCSprite:createWithSpriteFrameName("acDE_icon_win.png",showBattle)
		else
			resultSp=LuaCCSprite:createWithSpriteFrameName("acDE_icon_lose.png",showBattle)
		end
		resultSp:setScale(scale)
    	resultSp:setPosition(ccp(bgWidth-resultSp:getContentSize().width/2*scale-30, 50))
    	resultSp:setTouchPriority(-(self.layerNum-1)*20-2)
		resultSp:setIsSallow(true)
    	backSprie:addChild(resultSp)


		return cell
	elseif fn=="ccTouchBegan" then
		self.isMoved=false
		return true
	elseif fn=="ccTouchMoved" then
		self.isMoved=true
	elseif fn=="ccTouchEnded"  then

	end
end

--点击了cell或cell上某个按钮
function expeditionReportDialogNew:cellClick(idx)
    if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
		if battleScene.isBattleing==true then
			do return end
		end
        PlayEffect(audioCfg.mouseClick)

		local num=expeditionVoApi:getNum()
		if self.mailClick==0 then
			self.mailClick=1
			local reportVoTab=expeditionVoApi:getReportList()
			local reportVo=reportVoTab[idx+1]
			if reportVo==nil then
				do return end
			end
			if reportVo.reportFlag and reportVo.reportFlag == 1 then
				self:showDetailDialog(reportVo)
			else
				local function showDetail(newReportVo)
					self:showDetailDialog(newReportVo)
				end
                expeditionVoApi:getReportContent(reportVo.rid,showDetail)
			end
		end
    end
end

function expeditionReportDialogNew:showDetailDialog(report)
	if report then
		require "luascript/script/game/scene/gamedialog/expedition/expeditionReportDetailDialog"
		local layerNum=self.layerNum+1
		local td=expeditionReportDetailDialog:new(layerNum,report)
		local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("arena_report_title"),false,layerNum)
		sceneGame:addChild(dialog,layerNum)
	end
end

function expeditionReportDialogNew:tick()
	if self.mailClick>0 then
		self.mailClick=0
	end
	local flag=expeditionVoApi:getFlag()
	if flag==0 then
		self:refresh()
		expeditionVoApi:setFlag(1)
	end
end

function expeditionReportDialogNew:refresh()
	if self~=nil then
		if self.noEmailLabel then
			if expeditionVoApi:getNum()==0 then
				self.noEmailLabel:setVisible(true)
			else
				self.noEmailLabel:setVisible(false)
			end
		end
		if self.tv~=nil then
			self.tv:reloadData()
		end
	end
end

function expeditionReportDialogNew:dispose()
	G_rp("public/defenceEnemy/defenceEnemyImage")

	self.mailClick=nil
	self.canClick=nil
	self.normalHeight=nil
	self.tvHeight=nil
	self.noEmailLabel=nil
	
    self.bgLayer=nil
    self.layerNum=nil
end






