resourceWarReportDialog=commonDialog:new()

function resourceWarReportDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
	
	self.normalHeight=120
	self.writeBtn=nil
	self.deleteBtn=nil
	self.unreadLabel=nil
	self.totalLabel=nil
	self.tvHeight=nil
	self.canClick=false
	self.mailClick=0
	self.noEmailLabel=nil
	
    self.bgLayer=nil
    self.layerNum=nil
	
    return nc
end

function resourceWarReportDialog:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.reqData={}
    self.reqLen=0
    self:initTableView()
    return self.bgLayer
end

--设置对话框里的tableView
function resourceWarReportDialog:initTableView()
	self.tvWidth=G_SW-20
	self.tvHeight=self.bgLayer:getContentSize().height-160
	
	self.noEmailLabel=GetTTFLabel(getlocal("alliance_war_no_record"),G_t5)
	self.noEmailLabel:setPosition(getCenterPoint(self.bgLayer))
	-- self.noEmailLabel:setColor(G_ColorGray)
	self.bgLayer:addChild(self.noEmailLabel,2)
	self.noEmailLabel:setVisible(false)
	self:initTv()
end

function resourceWarReportDialog:updateUI(reqData)
	self.reqData=reqData or {}

	local function sortFun(a, b)
		if a[1] and b[1] and tonumber(a[1])>tonumber(b[1]) then
			return true
		end
	end
	table.sort(self.reqData, sortFun)

    self.reqLen=SizeOfTable(self.reqData)
    self.tv:reloadData()
    if self.reqLen>0 then
		self.noEmailLabel:setVisible(false)
	else
		self.noEmailLabel:setVisible(true)
	end
end

function resourceWarReportDialog:initTv()
	local function callBack(...)
    	return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
 	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.tvWidth,self.tvHeight),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(10,5))
    self.bgLayer:addChild(self.tv,2)
    self.tv:setMaxDisToBottomOrTop(self.normalHeight)
end


--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function resourceWarReportDialog:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		return self.reqLen
	elseif fn=="tableCellSizeForIndex" then
		local tmpSize
		tmpSize=CCSizeMake(self.tvWidth,self.normalHeight)
		return  tmpSize
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()
		
		local rect = CCRect(0, 0, 50, 50);
		local capInSet = CCRect(20, 20, 10, 10);
		local function cellClick(hd,fn,idx)
			return self:cellClick(idx)
		end
		local backSprie

		-- "1670788019",               // 时间
  --       "4000486",                  // uid
  --       "pl0004864942",             // 名字
  --       "1",                        // 1进攻 2防守
  --       "0",                        // 是否胜利
  --       "1",                        // 地图号
  --       "1"                         // 地图块

		local reportVo=self.reqData[idx+1] or {}
		local time=reportVo[1]
		local enemyName=reportVo[3]
		local isRead=reportVo.isRead
		local isAtt=tostring(reportVo[4])=="1"
		local isVictory=tostring(reportVo[5])=="1"
		local groupIdx=resourcesWarVoApi:getVo().group
		-- print("fjlsdjfldsjflsdjf", groupIdx, reportVo[6], reportVo[7])
		-- print(resourceFightCfg.map[groupIdx],"resourceFightCfg.map[groupIdx]")
		-- print(resourceFightCfg.map[groupIdx][tonumber(reportVo[6])],"xxxss")
		-- G_dayin(resourceFightCfg.map[groupIdx][tonumber(reportVo[6])])
		-- G_dayin(resourceFightCfg.map[groupIdx][tonumber(reportVo[6])][tonumber(reportVo[7])])
		local n1=tonumber(reportVo[6])
		local n2=tonumber(reportVo[7])
		-- local fCfg=resourceFightCfg.map[groupIdx][n1][n2]
		local fCfg
		if resourceFightCfg.map[groupIdx] then
			if resourceFightCfg.map[groupIdx][n1] then
				G_dayin(resourceFightCfg.map[groupIdx][n1])
				if resourceFightCfg.map[groupIdx][n1][n2] then
					G_dayin(resourceFightCfg.map[groupIdx][n1][n2])
					fCfg=resourceFightCfg.map[groupIdx][n1][n2]
				end
			end
		end
		local cellCfg=resourcesWarCellVoApi:getCellCfg2(fCfg[1], fCfg[2])

		
		if isRead==1 then
			backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("letterBgRead.png",capInSet,cellClick)
		else
			backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("letterBgNoRead.png",capInSet,cellClick)
		end
		backSprie:setContentSize(CCSizeMake(self.tvWidth,self.normalHeight-2))
		backSprie:ignoreAnchorPointForPosition(false);
		backSprie:setAnchorPoint(ccp(0,0));
		backSprie:setTag(idx)
		backSprie:setIsSallow(false)
		backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
		backSprie:setPosition(ccp(0,0));
		-- cell:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-60, self.normalHeight))
		cell:addChild(backSprie,1)

		local bgWidth=backSprie:getContentSize().width
		local bgHeight=backSprie:getContentSize().height
		
		local emailIcon
		if isRead==1 then
			emailIcon=CCSprite:createWithSpriteFrameName("resourceWar_email2.png")
		else
			emailIcon=CCSprite:createWithSpriteFrameName("resourceWar_email1.png")
		end
		emailIcon:setPosition(ccp(50,bgHeight/2-10))
		backSprie:addChild(emailIcon,2)


		G_addSp(backSprie, ccp(0,bgHeight), "resourceWar_titleLbBkg.png", {anchorCcp=ccp(0,1)})
		G_addLb(backSprie, ccp(20, bgHeight-28), getlocal("resourceWar_lb22"), 20, {anchorCcp=ccp(0,0)})

		local fColor=isVictory==true and G_ColorEquipGreen or G_ColorRed
		local fStr1=isAtt==true and getlocal("resourceWar_lb31") or getlocal("resourceWar_lb32")
		local fStr2=isVictory==true and getlocal("resourceWar_lb20") or getlocal("resourceWar_lb21")

		G_addLb(backSprie, ccp(120, bgHeight*0.5-15), fStr1.." "..fStr2, 20, {anchorCcp=ccp(0,0.5), childNum=2, fColor=fColor})

		local timeStr=G_getDataTimeStr(time)
		local timeLabel=GetTTFLabel(timeStr,G_t5)
		timeLabel:setAnchorPoint(ccp(1,0.5))
		timeLabel:setPosition(self.tvWidth-10,bgHeight-20)
		backSprie:addChild(timeLabel,2)
		

		local function showBattle()
			-- if G_checkClickEnable()==false then
   --              do
   --                  return
   --              end
   --          else
   --              base.setWaitTime=G_getCurDeviceMillTime()
   --          end
			-- if battleScene.isBattleing==true then
			-- 	do return end
			-- end
			-- if reportVo.report==nil or SizeOfTable(reportVo.report)==0 then
			-- 	smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("fight_content_result_no_play"),true,self.layerNum+1)
			-- else
			-- 	local isAttacker=false
			-- 	if reportVo.type==1 then
			-- 		isAttacker=true
			-- 	end
			-- 	local data={data=reportVo,isAttacker=isAttacker,isReport=true}
			-- 	battleScene:initData(data)
			-- end
		end
		local resultSp
		local scale=1
		if isVictory==true then
			resultSp=LuaCCSprite:createWithSpriteFrameName("resourceWar_v1.png",showBattle)
		else
			resultSp=LuaCCSprite:createWithSpriteFrameName("resourceWar_v2.png",showBattle)
		end
		resultSp:setScale(scale)
    	resultSp:setPosition(ccp(bgWidth-resultSp:getContentSize().width/2*scale-30,bgHeight/2-15))
    	resultSp:setTouchPriority(-(self.layerNum-1)*20-2)
		resultSp:setIsSallow(true)
    	cell:addChild(resultSp,2)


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
function resourceWarReportDialog:cellClick(idx)
	if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
		if battleScene.isBattleing==true then
			do return end
		end
        PlayEffect(audioCfg.mouseClick)

        local rVo=self.reqData[idx+1] or {}

		-- if self.mailClick==0 then
		-- 	self.mailClick=1
			local reportVo=resourceWarReportVoApi:getReportVo(rVo[1])
			-- self:showDetailDialog(reportVo)
			if reportVo==nil then
				local function militaryReadCallback(report)
					local reportVo=resourceWarReportVoApi:addReportVo(report)
                    -- local isSame=resourceWarReportVoApi:setIsRead(reportVo.rid)
        
					if self==nil or self.tv==nil then
						do return end
					end
					if self.reqData[idx+1].isRead==0 then
                    	self.reqData[idx+1].isRead=1
                    	local recordPoint = self.tv:getRecordPoint()
						self:refresh()
						self.tv:recoverToRecordPoint(recordPoint)
					end
					self:showDetailDialog(reportVo)
				end
				resourcesWarVoApi:resourceFight_getBattleLogDetail(rVo[1], militaryReadCallback)
			else
				self:showDetailDialog(reportVo)
			end

		-- end
    end
end

function resourceWarReportDialog:showDetailDialog(report)
	if report then
		local layerNum=self.layerNum+1
		local td=resourceWarReportDetailDialog:new(layerNum,report)
		local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("arena_report_title"),false,layerNum)
		sceneGame:addChild(dialog,layerNum)
	end
end

-- function resourceWarReportDialog:tick()
-- 	if self.mailClick>0 then
-- 		self.mailClick=0
-- 	end
-- 	local flag=arenaReportVoApi:getFlag()
-- 	if flag==0 then
-- 		self:refresh()
-- 		arenaReportVoApi:setFlag(1)
-- 	end
-- end

function resourceWarReportDialog:refresh()
	if self~=nil then
		if self.noEmailLabel then
			if self.reqLen>0 then
				self.noEmailLabel:setVisible(false)
			else
				self.noEmailLabel:setVisible(true)
			end
		end
		if self.tv~=nil then
			self.tv:reloadData()
		end
	end
end

function resourceWarReportDialog:dispose()
	self.mailClick=nil
	self.canClick=nil
	self.normalHeight=nil
	self.writeBtn=nil
	self.deleteBtn=nil
	self.unreadLabel=nil
	self.totalLabel=nil
	self.tvHeight=nil
	self.noEmailLabel=nil
	
    self.bgLayer=nil
    self.layerNum=nil

end






