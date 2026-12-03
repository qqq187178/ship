localWarSetOfficeSmallDialog=newSmallDialog:new()

function localWarSetOfficeSmallDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	self.dialogHeight=750
	self.dialogWidth=536
	-- self.pageCellNum=10
	self.cellHeight=75
	self.allianceMem={}
	self.selectedMemId=0

	return nc
end

function localWarSetOfficeSmallDialog:initOtherParams(params)
    if params then
        if params.officeId then
            self.officeId = params.officeId
        end
        if params.index then
            self.index = params.index
        end
    end
end

function localWarSetOfficeSmallDialog:updateAllianceMember()
	if self.officeId==10 then
		self.allianceMem=G_clone(localWarVoApi:getSlaveList())
	else
		local selfAlliance=allianceVoApi:getSelfAlliance()
		if selfAlliance then
			local memTab=G_clone(allianceMemberVoApi:getMemberTab())
			self.allianceMem=memTab
			local featList=localWarVoApi:getAllianceMemFeatList()
			for k,v in pairs(self.allianceMem) do
				v.uid=tonumber(v.uid)
				v.feat=0
				for m,n in pairs(featList) do
					if v and v.uid and m and n and tonumber(m) and tonumber(v.uid)==tonumber(m) then
						v.feat=tonumber(n) or 0
					end
				end
			end
		end
	end
	if self.allianceMem and SizeOfTable(self.allianceMem)>0 then
		local tempTab={}
		local officeTab=localWarVoApi:getOfficeTab()
		for k,v in pairs(officeTab) do
			if v and SizeOfTable(v)>0 then
				-- if k=="j10" then
					for m,n in pairs(v) do
						if n and SizeOfTable(n)>0 then
							local uid=n[1]
							table.insert(tempTab,uid)
						end
					end
				-- else
				-- 	local uid=v[1]
				-- 	table.insert(tempTab,uid)
				-- end
			end
		end
		for k,v in pairs(tempTab) do
			for m,n in pairs(self.allianceMem) do
				if v and n and n.uid and tonumber(n.uid)==tonumber(v) then
					table.remove(self.allianceMem,m)
				end
			end
		end
		local function sortFunc(a,b)
			if a and b then
				if a.feat and b.feat and a.feat~=b.feat then
					return a.feat>b.feat
				elseif tonumber(a.uid) and tonumber(b.uid) then
					return tonumber(a.uid)<tonumber(b.uid)
				end
			end
		end
		table.sort(self.allianceMem,sortFunc)
	end
end

function localWarSetOfficeSmallDialog:initContent()
	if self.officeId==nil then
		do return end
	end

	self:updateAllianceMember()
	if self.allianceMem and self.allianceMem[1] then
		self.selectedMemId=self.allianceMem[1].uid or 0
	end
	
	local cfg=localWarCfg.jobs[self.officeId]
	local title=cfg.title
	local pic=cfg.pic
	local buff=cfg.buff
	local buffStr=""
	for k,v in pairs(buff) do
		if v then
			if buffStr=="" then
				buffStr=localWarVoApi:getBuffStr(v)
			else
				buffStr=buffStr.."\n"..localWarVoApi:getBuffStr(v)
			end
		end
	end

	local officeBg=G_addSp(self.contentBg, ccp(20, self.dialogHeight-80), "iconBg_blue.png", {anchorCcp=ccp(0,1)})
	local psp = G_addSp(officeBg, G_getC(officeBg), pic, {anchorCcp=ccp(0.5, 0.5)})
	psp:setScale(100/G_getW(psp))

	if buff and #buff==1 then
		G_addWrapLb(self.contentBg, ccp(136,self.dialogHeight-90), buffStr, G_getLS(20,18), self.dialogWidth-40, {anchorCcp=ccp(0, 1)})
	else
    	local lbView = G_addLabelView(self.contentBg, self.layerNum, ccp(136, self.dialogHeight-186), CCSizeMake(self.dialogWidth-160, 120), buffStr, {fontsize=20, touchNum=5, verticalTextAlignment=kCCVerticalTextAlignmentTop})
    	lbView:setScale(0.9)
    end


	local titleY = self.dialogHeight - 220
	G_addScale9Sp(self.contentBg, ccp(self.dialogWidth*0.5, titleY), "localWarNew_officeTitleBkg3.png", CCRect(20, 20, 1, 1), CCSizeMake(self.dialogWidth-10,40), {anchorCcp=ccp(0.5,0.5), childNum=1})
	G_addWrapLb(self.contentBg, ccp(60,titleY), getlocal("alliance_list_scene_operator"), G_getLS(20,18), 100, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
	G_addWrapLb(self.contentBg, ccp(220,titleY), getlocal("alliance_scene_button_info_name"), G_getLS(20,18), 100, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
	G_addWrapLb(self.contentBg, ccp(380,titleY), getlocal("local_war_help_title8"), G_getLS(20,18), 100, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
	G_addWrapLb(self.contentBg, ccp(460,titleY), getlocal("local_war_alliance_feat"), G_getLS(20,18), 100, {anchorCcp=ccp(0.5, 0.5), lbType="center"})

	local function callBack(...)
    	return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
 	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.dialogWidth,titleY-30-100),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    self.tv:setPosition(ccp(0,100))
    self.contentBg:addChild(self.tv,1)
    self.tv:setMaxDisToBottomOrTop(self.cellHeight)

	G_addWrapLb(self.contentBg, ccp(20,100), getlocal("local_war_office_no_change"), G_getLS(20,18), self.dialogWidth-40, {anchorCcp=ccp(0, 0.5), lbType="center", fColor=G_ColorRed})

	local function onPromoteHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if self.officeId and self.selectedMemId and self.selectedMemId>0 then
        	local jobid=self.officeId
        	local memuid=self.selectedMemId
	        local function setOfficeCallback()
				local nameStr=""
				if self.allianceMem then
					for k,v in pairs(self.allianceMem) do
						if v and v.uid==memuid then
							nameStr=G_getShowNameForGm(v.uid,v.name)
						end
					end
				end
				local officeStr=""
	        	if localWarCfg.jobs[jobid] and localWarCfg.jobs[jobid].title then
	        		officeStr=getlocal(localWarCfg.jobs[jobid].title)
	        	end
	        	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("local_war_office_set_success",{nameStr,officeStr}),30)
	        	self:close()
	        end
			localWarVoApi:setOffice(jobid,memuid,setOfficeCallback)
		end
	end
	local pStr=""
	if self.officeId==10 then
		pStr=getlocal("local_war_office_enslave")
	else
		pStr=getlocal("local_war_office_promoted")
	end
	local promoteItem=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",onPromoteHandler,nil,pStr,20)
	local promoteMenu=CCMenu:createWithItem(promoteItem)
	promoteMenu:setTouchPriority(-(self.layerNum-1)*20-4)
	promoteMenu:setPosition(self.dialogWidth*0.5, 40)
	self.contentBg:addChild(promoteMenu)
	if self.allianceMem and SizeOfTable(self.allianceMem)>0 then
	else
		promoteItem:setEnabled(false)
	end

end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function localWarSetOfficeSmallDialog:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		local num=(#self.allianceMem)
    	return num
	elseif fn=="tableCellSizeForIndex" then
		local tmpSize
		tmpSize=CCSizeMake(self.dialogWidth,self.cellHeight)
		return  tmpSize
	elseif fn=="tableCellAtIndex" then
    	local cell=CCTableViewCell:new()
    	cell:autorelease()

		local cellBkg = G_addScale9Sp(cell, ccp(self.dialogWidth*0.5, self.cellHeight*0.5), "localWarNew_officeSelectBkg.png", CCRect(20, 20, 1, 1), CCSizeMake(self.dialogWidth-10,self.cellHeight-10), {anchorCcp=ccp(0.5,0.5), childNum=0})
		cellBkg:setOpacity(idx%2==1 and 255 or 0)

    	local midY=self.cellHeight/2

    	local memItem=self.allianceMem[idx+1]
    	local uid=memItem.uid
    	local name=memItem.name
    	local role=memItem.role
    	local feat=memItem.feat or 0

    	local function onClickCheckBox(object,name,tag)
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)

                local memItem=self.allianceMem[idx+1]
		    	local uid=memItem.uid
                if self.selectedMemId==uid then
                else
                	self.selectedMemId=uid
                	local recordPoint=self.tv:getRecordPoint()
					self.tv:reloadData()
					self.tv:recoverToRecordPoint(recordPoint)
                end
            end
    	end
    	local function nilFunc()
    	end
    	local checkBox=LuaCCSprite:createWithSpriteFrameName("localWarNew_selectBox.png",onClickCheckBox)
		checkBox:setPosition(ccp(60,midY))
		checkBox:setTouchPriority(-(self.layerNum-1)*20-4)
		checkBox:setTag(1)
		cell:addChild(checkBox)
		local uncheckBox=LuaCCSprite:createWithSpriteFrameName("localWarNew_selectBoxBkg.png",onClickCheckBox)
		uncheckBox:setPosition(ccp(60,midY))
		uncheckBox:setTouchPriority(-(self.layerNum-1)*20-4)
		uncheckBox:setTag(2)
		cell:addChild(uncheckBox)
    	if self.selectedMemId==uid then
    		checkBox:setVisible(true)
    		uncheckBox:setVisible(false)
    	else
    		checkBox:setVisible(false)
    		uncheckBox:setVisible(true)
    	end

    	local color=G_ColorWhite
    	local nameLb=GetTTFLabel(G_getShowNameForGm(uid,name),G_t6)
		nameLb:setPosition(ccp(220,midY))
		cell:addChild(nameLb)
		local roleSp
        if role==2 then
            roleSp=CCSprite:createWithSpriteFrameName("positiveHead.png")
        elseif role==1 then
            roleSp=CCSprite:createWithSpriteFrameName("deputyHead.png")
        else
            roleSp=CCSprite:createWithSpriteFrameName("soldierIcon.png")
        end
        roleSp:setPosition(ccp(380,midY))
        cell:addChild(roleSp)

		local featLb=GetTTFLabel(feat,G_t6)
		featLb:setPosition(ccp(460,midY))
		cell:addChild(featLb)
		featLb:setColor(G_ColorEquipGreen)

    	return cell
	elseif fn=="ccTouchBegan" then
		self.isMoved=false
		return true
	elseif fn=="ccTouchMoved" then
		self.isMoved=true
	elseif fn=="ccTouchEnded"  then

	end
end
