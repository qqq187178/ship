--require "luascript/script/componet/commonDialog"  服务器列表界面
serverListDialog=commonDialog:new()

function serverListDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
	self.recentLoginTab={}
	self.allServers={}
	self.countryTv=nil
	self.selectedCountry=nil
	self.countryTab={}
	--self.selectedBtn=nil
	self.countryLabel=nil
	self.bgSprieTab={}
	self.iconBgTab={}
    self.dialogOpened=0
    self.pageNum=0 --显示的页数
    self.perPageNum=50 --一页显示数量
    self.serverPageList={} --分页显示服务器列表
    self.selectPage=1 --当前选中那一页
    return nc
end

function serverListDialog:getShowByPage()
	if platCfg.platCfgShowServerListByPage[G_curPlatName()] then
		if SizeOfTable(serverCfg.allserver)==1 then
			return true
		end
	end
	return false
end

function serverListDialog:getDEServerPageList() -- 德国服务器列表
	if SizeOfTable(self.serverPageList)==0 then
		local allCfg=G_clone(serverCfg.allserver)
		local allserver={}
		--德国服务器要分组要区分语言

		for k,v in pairs(allCfg) do
			allserver=v
		end

		if allserver then
			-- 先把法语剔出来
			local euServerTb = {}
			local frServerTb = {}

			for k, v in pairs(allserver) do
				local serverName = v.name
				if string.find(serverName,"FR-")~=nil then
					table.insert(frServerTb, v)
				else
					table.insert(euServerTb, v)
				end
			end
			
			-- 排序
			local function sortFunc(a,b)
				if a and a.sortIdx and b and b.sortIdx then
					return a.sortIdx<b.sortIdx
				end
			end

			-- 德语服务器的处理
			for k,v in pairs(euServerTb) do
				if v.oldzoneid and tonumber(v.oldzoneid) and tonumber(v.oldzoneid)>0 then
					euServerTb[k].sortIdx=tonumber(v.oldzoneid)
				elseif v.zoneid then
					euServerTb[k].sortIdx=tonumber(v.zoneid)
				end
                if true then
                    if v.oldzoneid and tonumber(v.oldzoneid) and tonumber(v.oldzoneid)>=601 and tonumber(v.oldzoneid)<=607 then
                        euServerTb[k].sortIdx=(tonumber(v.oldzoneid)-607)
                    elseif tonumber(v.zoneid)>=601 and tonumber(v.zoneid)<=607 then
						euServerTb[k].sortIdx=(tonumber(v.zoneid)-607)
                    end
                end
			end

			local totalNum=SizeOfTable(euServerTb)
			for k,v in pairs(euServerTb) do
				local pageNum=math.ceil(totalNum/self.perPageNum) -- 需要显示的总页数
				local page=math.ceil(k/self.perPageNum)
				local index=(pageNum-page+1)
				if self.serverPageList[index]==nil then
					self.serverPageList[index]={}
				end
				
				table.insert(self.serverPageList[index],v)
			end

			-- 法语服务器的处理
			local euTotalPageNUm = math.ceil(totalNum/self.perPageNum)
			for k,v in pairs(frServerTb) do
				if v.oldzoneid and tonumber(v.oldzoneid) and tonumber(v.oldzoneid)>0 then
					frServerTb[k].sortIdx=tonumber(v.oldzoneid)
				elseif v.zoneid then
					frServerTb[k].sortIdx=tonumber(v.zoneid)
				end
                if true then
                    if v.oldzoneid and tonumber(v.oldzoneid) and tonumber(v.oldzoneid)>=601 and tonumber(v.oldzoneid)<=607 then
                        frServerTb[k].sortIdx=(tonumber(v.oldzoneid)-607)
                    elseif tonumber(v.zoneid)>=601 and tonumber(v.zoneid)<=607 then
						frServerTb[k].sortIdx=(tonumber(v.zoneid)-607)
                    end
                end
			end

			table.sort(frServerTb,sortFunc)
			for k,v in pairs(frServerTb) do
				local pageNum=1 -- 只有7个服务器，以后不会再多了
				local index=euTotalPageNUm + 1
				if self.serverPageList[index]==nil then
					self.serverPageList[index]={}
				end
				
				table.insert(self.serverPageList[index],v)
			end
		end
	end
	return self.serverPageList
end

function serverListDialog:getCommonServerPageList() -- 正常的只有一种语言的
	if SizeOfTable(self.serverPageList)==0 then
		local allCfg=G_clone(serverCfg.allserver)
		local allserver={}
		--分页只对一种语言有效
		for k,v in pairs(allCfg) do
			allserver=v
		end
		if allserver then

			-- 3k服务器列表需要过滤掉601~727服（ios迁移）
			if G_curPlatName()=="9001001" or G_curPlatName()=="9001007" then

				-- 先从小到大排序
				local function sortFunc(a,b)
					if a and a.zoneid and b and b.zoneid and tonumber(a.zoneid) and tonumber(b.zoneid) then
						return tonumber(a.zoneid) < tonumber(b.zoneid)
					end
					return false
				end
				table.sort(allserver,sortFunc)

				-- 再从末尾开始移除
				local len = SizeOfTable(allserver)
				for i = len, 1, -1 do
					local v = allserver[i]
					if v and v.zoneid and tonumber(v.zoneid) and (tonumber(v.zoneid) >= 601 and tonumber(v.zoneid) <= 727) then
						table.remove(allserver, i)
					end
				end
			end

			for k,v in pairs(allserver) do
				if v.oldzoneid and tonumber(v.oldzoneid) and tonumber(v.oldzoneid)>0 then
					allserver[k].sortIdx=tonumber(v.oldzoneid)
				elseif v.zoneid then
					allserver[k].sortIdx=tonumber(v.zoneid)
				end
                if G_curPlatName()=="9005001" or G_curPlatName()=="9005002" or G_curPlatName()=="9005047" then
                    if v.oldzoneid and tonumber(v.oldzoneid) and tonumber(v.oldzoneid)>=601 and tonumber(v.oldzoneid)<=607 then
                        allserver[k].sortIdx=(tonumber(v.oldzoneid)-607)
                    elseif tonumber(v.zoneid)>=601 and tonumber(v.zoneid)<=607 then
                         allserver[k].sortIdx=(tonumber(v.zoneid)-607)
                    end
                end
			end
			local function sortFunc(a,b)
				if a and a.sortIdx and b and b.sortIdx then
					return a.sortIdx<b.sortIdx
				end
			end
			table.sort(allserver,sortFunc)
			local totalNum=SizeOfTable(allserver)
			for k,v in pairs(allserver) do
				local pageNum=math.ceil(totalNum/self.perPageNum)
				local page=math.ceil(k/self.perPageNum)
				local index=pageNum-page+1
				if self.serverPageList[index]==nil then
					self.serverPageList[index]={}
				end
				
				table.insert(self.serverPageList[index],v)
			end
		end
	end
	return self.serverPageList
end

function serverListDialog:get3KiosServerPageList() -- 国内3kios601~727服务器特殊处理
	if SizeOfTable(self.serverPageList)==0 then
		local allCfg=G_clone(serverCfg.allserver)
		local allserver={}
		for k,v in pairs(allCfg) do
			allserver=v
		end
		if allserver then
			-- 先把601~727剔出来
			local euServerTb = {}
			local frServerTb = {}

			for k, v in pairs(allserver) do
				local sid = tonumber(v.zoneid) or 0
				if sid >= 601 and sid <= 727 then
					table.insert(frServerTb, v)
				else
					if sid >= 128 then
						table.insert(euServerTb, v)
					end
				end
			end
			
			-- 排序
			local function sortFunc(a,b)
				if a and a.sortIdx and b and b.sortIdx then
					return a.sortIdx<b.sortIdx
				end
			end

			-- 3k混服的处理
			for k,v in pairs(euServerTb) do
				if v.oldzoneid and tonumber(v.oldzoneid) and tonumber(v.oldzoneid)>0 then
					euServerTb[k].sortIdx=tonumber(v.oldzoneid)
				elseif v.zoneid then
					euServerTb[k].sortIdx=tonumber(v.zoneid)
				end
			end

			local totalNum=SizeOfTable(euServerTb)
			for k,v in pairs(euServerTb) do
				local pageNum=math.ceil(totalNum/self.perPageNum) -- 需要显示的总页数
				local page=math.ceil(k/self.perPageNum)
				local index=(pageNum-page+1)
				if self.serverPageList[index]==nil then
					self.serverPageList[index]={}
				end
				
				table.insert(self.serverPageList[index],v)
			end

			-- 3kios老服迁移的处理
			local euTotalPageNUm = math.ceil(totalNum/self.perPageNum)
			for k,v in pairs(frServerTb) do
				if v.oldzoneid and tonumber(v.oldzoneid) and tonumber(v.oldzoneid)>0 then
					frServerTb[k].sortIdx=tonumber(v.oldzoneid)
				elseif v.zoneid then
					frServerTb[k].sortIdx=tonumber(v.zoneid)
				end
                if true then
                    if v.oldzoneid and tonumber(v.oldzoneid) and tonumber(v.oldzoneid)>=601 and tonumber(v.oldzoneid)<=727 then
                        frServerTb[k].sortIdx=(tonumber(v.oldzoneid)-727)
                    elseif tonumber(v.zoneid)>=601 and tonumber(v.zoneid)<=727 then
						frServerTb[k].sortIdx=(tonumber(v.zoneid)-727)
                    end
                end
			end

			table.sort(frServerTb,sortFunc)
			for k,v in pairs(frServerTb) do
				local pageNum=1 -- 只有127个服务器，以后不会再多了
				local index=euTotalPageNUm + 1
				if self.serverPageList[index]==nil then
					self.serverPageList[index]={}
				end
				
				table.insert(self.serverPageList[index],v)
			end
		end
	end
	return self.serverPageList
end

function serverListDialog:getServerPageList()
	if G_isGermony() == true then
		return self:getDEServerPageList()
	elseif G_curPlatName()=="9002002" then -- 3kios
		return self:get3KiosServerPageList()
	else
		return self:getCommonServerPageList()
	end
end

--设置或修改每个Tab页签
function serverListDialog:resetTab()
    local index=0
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v

         if index==0 then
         tabBtnItem:setPosition(self.bgSize.width/2-tabBtnItem:getContentSize().width/2,self.bgSize.height-tabBtnItem:getContentSize().height*1.5)
         elseif index==1 then
         tabBtnItem:setPosition(self.bgSize.width/2+tabBtnItem:getContentSize().width/2,self.bgSize.height-tabBtnItem:getContentSize().height*1.5)
         end
         if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
         end
         index=index+1
    end
end

--设置对话框里的tableView
function serverListDialog:initTableView()
    if G_getServerCfgFromHttp~=nil then
            G_getServerCfgFromHttp(true)
    end
    
    --====检查有无重复=====
    local tmpLgTb={}
    local tmpRectLg
    for i=1,100 do
        tmpRectLg=CCUserDefault:sharedUserDefault():getStringForKey(tostring(G_local_rectLoginSvr..i))
        if tmpRectLg~="" then
             if tmpLgTb[tmpRectLg]~=nil then
                  CCUserDefault:sharedUserDefault():setStringForKey(tostring(G_local_rectLoginSvr..i),"")
                      CCUserDefault:sharedUserDefault():flush()
             else
                tmpLgTb[tmpRectLg]=tmpRectLg
             end
        end
    end
    --====================

    
    

	self.recentLogin={} --最近登陆的服务器
    local rectLg
    for i=1,100 do
        rectLg=CCUserDefault:sharedUserDefault():getStringForKey(tostring(G_local_rectLoginSvr..i))
        if rectLg~="" then
             local k1,k2=Split(rectLg,",")[1],Split(rectLg,",")[2]
             -- print("最近登录的服务器",k1,k2)
             if serverCfg:checkServerValid(k1,k2) then  --当前有效的登陆过的服务器
                table.insert(self.recentLogin,1,{k1=k1,k2=k2})
             end
        end
    end
	
	local serverData=CCUserDefault:sharedUserDefault():getStringForKey(tostring(G_local_lastLoginSvr))
	if serverData~=nil then
		self.selectedCountry=Split(serverData,",")[1]
        if self.allServers[self.selectedCountry]==nil then
            self.selectedCountry=nil
        end
	end
    --[[
	self.allServers=serverCfg.allserver --所有的服务器
    local ctable={}
    for k,v in pairs(serverCfg.allserver) do
        if self.selectedCountry==nil or self.selectedCountry=="" then
            self.selectedCountry=k --当前选择的国家
        end
        table.insert(ctable,k)
    end
	self.countryTab=ctable  --国家  
	]]
	
    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
 self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,self.bgLayer:getContentSize().height-200),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(25,30))
    self.bgLayer:addChild(self.tv,2)
    self.tv:setMaxDisToBottomOrTop(120)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function serverListDialog:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		if self.selectedTabIndex==0 then
			-- if G_getCurChoseLanguage()=="ru"then
			-- 	return SizeOfTable(self.recentLogin)
			-- else
				return math.ceil(SizeOfTable(self.recentLogin)/2)
			--end
		elseif self.selectedTabIndex==1 then
			if self:getShowByPage()==true then
				local num=0
				local serverPageList=self:getServerPageList()
				local pageList=serverPageList[self.selectPage]
				if pageList then
					if G_getCurChoseLanguage()=="ru"then
						num=SizeOfTable(pageList)
					else
						num=math.ceil(SizeOfTable(pageList)/2)
					end
				end
				return num
			else
				if G_getCurChoseLanguage()=="ru"then
					return SizeOfTable(self.allServers[self.selectedCountry])
				else
					return math.ceil(SizeOfTable(self.allServers[self.selectedCountry])/2)
				end
			end
		end
	elseif fn=="tableCellSizeForIndex" then
	   local tmpSize=CCSizeMake(400,120)
	   return  tmpSize
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()
		
		local showServer
		if self.selectedTabIndex==0 then
			showServer=self.recentLogin
			local function clickHandler(tag,object)
				if self and self.tv and self.tv:getIsScrolled()==true then
					do return end
				end
                PlayEffect(audioCfg.mouseClick)
                
				if base.lastSelectedServer~=nil then
					local loginServer=Split(base.lastSelectedServer,",")
					if loginServer[1]==showServer[tag].k1 and loginServer[2]==showServer[tag].k2 then
						smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("alreadyLogin"),true,self.layerNum+1)
						do return end
					end
				end
               if loginScene.isShowing==true then --先打开登陆页面
                    print("当前选择是",showServer[tag].k1..","..showServer[tag].k2)
                    loginScene:setSelectServer(showServer[tag].k1..","..showServer[tag].k2)
                    self:close()
               else
                    loginScene:setSelectServer(showServer[tag].k1..","..showServer[tag].k2)
                    local svrCfg=serverCfg.allserver[showServer[tag].k1]
                    local cselSvr
                    for kk,vv in pairs(svrCfg) do
                         if vv.name==showServer[tag].k2 then
                            cselSvr=vv
                         end
                    end
                    if G_curPlatName()=="9003079" or G_curPlatName()=="9010001" then
                        PlatformManage:shared():loginOut()
                    end
                    if G_curPlatName()=="9009001" or G_curPlatName()=="9009002" or G_curPlatName()=="9009005" or G_curPlatName()=="9014005" then
                        PlatformManage:shared():switchAccount()
                    end
                    base:changeServer(cselSvr.ip,cselSvr.port)
               end
			end
			local rowNum=2
			-- if G_getCurChoseLanguage()=="ru" then
			-- 	rowNum =1
			-- end
			for i=1,rowNum do
				if showServer[idx*rowNum+i] then
					local serverName=GetServerName(showServer[idx*rowNum+i].k2)
					local buttonItem=GetButtonItem("ServerBgBtn.png","ServerBgBtn_Down.png","ServerBgBtn.png",clickHandler,idx*rowNum+i)
				    local buttonMenu=CCMenu:createWithItem(buttonItem)
					--buttonMenu:setPosition(ccp(i*(buttonItem:getContentSize().width+22)-40,120/2))
					if rowNum ==2 then
						buttonMenu:setPosition(ccp(i*(buttonItem:getContentSize().width+180)-115,120/2))
					elseif rowNum ==1 then
						buttonMenu:setPosition(ccp(300,120/2))
					end
				    buttonMenu:setTouchPriority(-(self.layerNum-1)*20-2)
					--buttonMenu:setScaleX(0.8)
				   	cell:addChild(buttonMenu)

				   	--local serverNameLabel=GetTTFLabel(serverName,25)

				   	local lbWidth = 0
				   	local tempLb = GetTTFLabel(serverName,G_t11)
				   	local serverNameLabel=GetTTFLabelWrap(serverName,G_t11,CCSizeMake(250,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)

				   	if tempLb:getContentSize().width<250 then
				   		lbWidth = tempLb:getContentSize().width
				   	else
				   		lbWidth = 250
				   	end

					local capInSet = CCRect(42, 26, 10, 10)
					local function cellClick(hd,fn,idx)
					end
					local serverTxtSp=LuaCCScale9Sprite:createWithSpriteFrameName("ServerTxtBtn.png",capInSet,cellClick)
					serverTxtSp:setContentSize(CCSizeMake(lbWidth+20,serverNameLabel:getContentSize().height+20))
					serverTxtSp:ignoreAnchorPointForPosition(false)
					serverTxtSp:setAnchorPoint(ccp(0.5,0.5))
					--serverTxtSp:setTag(1000+idx)
					serverTxtSp:setIsSallow(false)
					serverTxtSp:setTouchPriority(-(self.layerNum-1)*20-2)
					serverTxtSp:setPosition(getCenterPoint(buttonItem))
					buttonItem:addChild(serverTxtSp,1)

					serverNameLabel:setPosition(getCenterPoint(serverTxtSp))
					serverTxtSp:addChild(serverNameLabel,1)
				end
			end
		elseif self.selectedTabIndex==1 then
			showServer={}
			if self:getShowByPage()==true then
				local serverPageList=self:getServerPageList()
				local pageList=serverPageList[self.selectPage]
				if pageList then
					-- for k,v in pairs(pageList) do
					-- 	if v and v[1] then
					-- 		table.insert(showServer,v[1])
					-- 	end
					-- end
					for index=#pageList,1,-1 do
		                table.insert(showServer,pageList[index])
		            end
				end
			else
				local tmpSvrTb=self.allServers[self.selectedCountry]
				if tmpSvrTb then
					for k,v in pairs(tmpSvrTb) do
						if v.oldzoneid and tonumber(v.oldzoneid) and tonumber(v.oldzoneid)>0 then
							tmpSvrTb[k].sortIdx=tonumber(v.oldzoneid)
						elseif v.zoneid then
							tmpSvrTb[k].sortIdx=tonumber(v.zoneid)
						end
		                if G_curPlatName()=="9005001" or G_curPlatName()=="9005002" or G_curPlatName()=="9005047" then
		                    if v.oldzoneid and tonumber(v.oldzoneid) and tonumber(v.oldzoneid)>=601 and tonumber(v.oldzoneid)<=607 then
		                        tmpSvrTb[k].sortIdx=(tonumber(v.oldzoneid)-607)
		                    elseif tonumber(v.zoneid)>=601 and tonumber(v.zoneid)<=607 then
		                         tmpSvrTb[k].sortIdx=(tonumber(v.zoneid)-607)
		                    end
		                end
					end
					local function sortFunc(a,b)
						if a and a.sortIdx and b and b.sortIdx then
							return a.sortIdx<b.sortIdx
						end
					end
					table.sort(tmpSvrTb,sortFunc)
				end
	            for idx=#tmpSvrTb,1,-1 do
	                table.insert(showServer,tmpSvrTb[idx])
	            end
            end

			local function clickHandler1(tag,object)
				if self and self.tv and self.tv:getIsScrolled()==true then
					do return end
				end
                PlayEffect(audioCfg.mouseClick)
				
				if base.lastSelectedServer~=nil then
					local loginServer=Split(base.lastSelectedServer,",")
					if loginServer[1]==self.selectedCountry and loginServer[2]==showServer[tag].name then
						smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("alreadyLogin"),true,self.layerNum+1)
						do return end
					end
				end
                local hasExistInRecent=false
                for kk,vv in pairs(self.recentLogin) do
                     if vv.k1==self.selectedCountry and vv.k2==showServer[tag].name then
                        hasExistInRecent=true
                     end
                end
                if  hasExistInRecent==false then
                    CCUserDefault:sharedUserDefault():setStringForKey(G_local_rectLoginSvr..(SizeOfTable(self.recentLogin)+1),self.selectedCountry..","..showServer[tag].name)
                end
               if loginScene.isShowing==true then --先打开登陆页面
                    loginScene:setSelectServer(self.selectedCountry..","..showServer[tag].name)
                    self:close()
               else
                    loginScene:setSelectServer(self.selectedCountry..","..showServer[tag].name)
                    if G_curPlatName()=="9003079" or G_curPlatName()=="9010001" then
                        PlatformManage:shared():loginOut()
                    end
                    if G_curPlatName()=="9009001" or G_curPlatName()=="9009002" or G_curPlatName()=="9009005" or G_curPlatName()=="9014005" then
                        PlatformManage:shared():switchAccount()
                    end
                    base:changeServer(showServer[tag].ip,showServer[tag].port)
               end
                
			end
			local rowNum1=2
			if G_getCurChoseLanguage()=="ru" then
				rowNum1 =1
			end
			for i=1,rowNum1 do
				if showServer[idx*rowNum1+i] then
					local serverName1=GetServerName(showServer[idx*rowNum1+i].name)
					local buttonItem1=GetButtonItem("ServerBgBtn.png","ServerBgBtn_Down.png","ServerBgBtn.png",clickHandler1,idx*rowNum1+i)
				    local buttonMenu1=CCMenu:createWithItem(buttonItem1)
				    --buttonMenu1:setPosition(ccp(i*(buttonItem1:getContentSize().width+16)-33,120/2))
					buttonMenu1:setPosition(ccp(i*(buttonItem1:getContentSize().width+125)-102,120/2))
					if rowNum1==2 then
						buttonMenu1:setPosition(ccp(i*(buttonItem1:getContentSize().width+125)-102,120/2))
					elseif rowNum1 == 1 then
						buttonMenu1:setPosition(ccp(220,120/2))
					end

				    buttonMenu1:setTouchPriority(-(self.layerNum-1)*20-2)
					--buttonMenu1:setScaleX(0.8)
				   	cell:addChild(buttonMenu1)
				   	--[[local lbWidth = 0
				   	local tempLb = GetTTFLabel(serverName1,25)
				   	local serverNameLabel1=GetTTFLabelWrap(serverName1,25,CCSizeMake(180,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)

				   	if tempLb:getContentSize().width<180 then
				   		lbWidth = tempLb:getContentSize().width
				   	else
				   		lbWidth = 180
				   	end
						]]
				   	local serverNameLabel1=GetTTFLabel(serverName1,G_t11)

					local capInSet = CCRect(42, 26, 10, 10)
					local function cellClick(hd,fn,idx)
					end
					local serverTxtSp1=LuaCCScale9Sprite:createWithSpriteFrameName("ServerTxtBtn.png",capInSet,cellClick)
					serverTxtSp1:setContentSize(CCSizeMake(serverNameLabel1:getContentSize().width+20,serverNameLabel1:getContentSize().height+20))
					serverTxtSp1:ignoreAnchorPointForPosition(false)
					serverTxtSp1:setAnchorPoint(ccp(0.5,0.5))
					--serverTxtSp1:setTag(1000+idx)
					serverTxtSp1:setIsSallow(false)
					serverTxtSp1:setTouchPriority(-(self.layerNum-1)*20-2)
					serverTxtSp1:setPosition(getCenterPoint(buttonItem1))
					buttonItem1:addChild(serverTxtSp1,1)

					serverNameLabel1:setPosition(getCenterPoint(serverTxtSp1))
					serverTxtSp1:addChild(serverNameLabel1,1)
				end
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

--点击tab页签 idx:索引
function serverListDialog:tabClick(idx)
    PlayEffect(audioCfg.mouseClick)
    if idx==1 then
        if G_getServerCfgFromHttp~=nil then
            G_getServerCfgFromHttp(true)
            	self.allServers=serverCfg.allserver --所有的服务器
            	--合服后按旧服务器排序
	        	if self.allServers then
		        	for c,allserver in pairs(self.allServers) do
		        		if allserver and SizeOfTable(allserver)>0 then
		        			for k,v in pairs(allserver) do
								if v.oldzoneid and tonumber(v.oldzoneid) and tonumber(v.oldzoneid)>0 then
									allserver[k].sortIdx=tonumber(v.oldzoneid)
								elseif v.zoneid then
									allserver[k].sortIdx=tonumber(v.zoneid)
								end
							end
							local function sortFunc(a,b)
								if a and a.sortIdx and b and b.sortIdx then
									return a.sortIdx<b.sortIdx
								end
							end
							table.sort(self.allServers[c],sortFunc)
		        		end
		        	end
		        end
                local ctable={}
                for k,v in pairs(serverCfg.allserver) do
                    if self.selectedCountry==nil or self.selectedCountry=="" then
                        self.selectedCountry=k --当前选择的国家
                    end
                    table.insert(ctable,k)
                end
                self.countryTab=ctable  --国家  
        end
    end
    for k,v in pairs(self.allTabs) do
		if v:getTag()==idx then
			v:setEnabled(false)
			self.selectedTabIndex=idx
			self.tv:reloadData()
			self:doUserHandler()
		else
		    v:setEnabled(true)
		end
    end
	
	if self.selectedTabIndex==1 then
		local function click(hd,fn,idx)
		end
		for i=1,3 do
			if self.bgSprieTab[i] then
				self.bgSprieTab[i]:setVisible(true)
			else
				local bgSprie
				if i==1 then
					bgSprie=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),click)
				    bgSprie:setContentSize(CCSizeMake(140, self.bgLayer:getContentSize().height-200))
				    bgSprie:setPosition(ccp(30,40))
					
				elseif i==2 then
					bgSprie=LuaCCScale9Sprite:createWithSpriteFrameName("TaskHeaderBg.png",CCRect(20, 20, 10, 10),click)
				    bgSprie:setContentSize(CCSizeMake(440, 80))
				    bgSprie:setPosition(ccp(170,self.bgLayer:getContentSize().height-240))
				elseif i==3 then
					bgSprie=LuaCCScale9Sprite:createWithSpriteFrameName("letterBgWrite.png",CCRect(20, 20, 10, 10),click)
				    bgSprie:setContentSize(CCSizeMake(440, self.bgLayer:getContentSize().height-280))
				    bgSprie:setPosition(ccp(170,40))
				end
				bgSprie:ignoreAnchorPointForPosition(false)
				bgSprie:setIsSallow(false)
				bgSprie:setTouchPriority(-(self.layerNum-1)*20-2)
			    bgSprie:setAnchorPoint(ccp(0,0))
			    self.bgLayer:addChild(bgSprie,1)
				
				table.insert(self.bgSprieTab,i,bgSprie)
			end
		end
		
	    local function ctvCallBack(...)
	       return self:ctvEventHandler(...)
	    end
	    local hd= LuaEventHandler:createHandler(ctvCallBack)
	 self.countryTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(150,self.bgLayer:getContentSize().height-230),nil)
	    self.countryTv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
	    self.countryTv:setPosition(ccp(35,60))
	    self.bgLayer:addChild(self.countryTv,2)
	    self.countryTv:setMaxDisToBottomOrTop(120)
		--[[
		self.tv:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-150,self.bgLayer:getContentSize().height-600))
		self.tv:setPosition(ccp(172,60))
		]]
		
		self.bgLayer:removeChild(self.tv,true)
		self.tv=nil
	    local function callBack(...)
	       return self:eventHandler(...)
	    end
	    local hd= LuaEventHandler:createHandler(callBack)
	 self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-150,self.bgLayer:getContentSize().height-310),nil)
	    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
	    self.tv:setPosition(ccp(167,60))
	    self.bgLayer:addChild(self.tv,2)
	    self.tv:setMaxDisToBottomOrTop(120)
		
		if self.countryLabel==nil then
			local languageStr=platCfg.platCfgLanDesc[self.selectedCountry]
			if languageStr~=nil  then
                if (G_curPlatName()=="9008001" or G_curPlatName()=="9008002" or G_curPlatName()=="9015001" or G_curPlatName()=="9015002" or G_curPlatName()=="9015004")  then
                    languageStr="Global"
                elseif (G_curPlatName()=="9005001" or G_curPlatName()=="9005002" or G_curPlatName()=="9005047")  then
                    languageStr="Europe"
                elseif (G_curPlatName()=="9014001" or G_curPlatName()=="9014002"  or G_curPlatName()=="9014005") then
                    languageStr="INDONESIA"
                end
			    self.countryLabel=GetTTFLabel(languageStr,G_t4)
			    self.countryLabel:setPosition(ccp(390,self.bgLayer:getContentSize().height-200))
			    self.bgLayer:addChild(self.countryLabel,2)
			end
		else
			self.countryLabel:setVisible(true)
		end
        --以下程序 根据用户设备当前选择的语言 设置默认选择服
        if SizeOfTable(serverCfg.allserver)>1 then
        local str=G_getOSCurrentLanguage() --获取设备当前选择的语言
        if platCfg.platCfgDeviceLangToGameLang[str]~=nil then
             str=platCfg.platCfgDeviceLangToGameLang[str]

        end
        if G_curPlatName()=="9014001" or G_curPlatName()=="9014002"  or G_curPlatName()=="9014005" then
            str="en"
        end
        if serverCfg.allserver[str]~=nil then --默认的语言有配置服务器
            if self.dialogOpened==0 then
                self:changeCountry(str)
            end
            self.dialogOpened=1

        end
        --以上程序 根据用户设备当前选择的语言 设置默认选择服

    end
		-- self:changeCountry("tw")
	else
		self.bgLayer:removeChild(self.tv,true)
		self.tv=nil
	    local function callBack(...)
	       return self:eventHandler(...)
	    end
	    local hd= LuaEventHandler:createHandler(callBack)
	 self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,self.bgLayer:getContentSize().height-210),nil)
	    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
	    self.tv:setPosition(ccp(25,40))
	    self.bgLayer:addChild(self.tv,2)
	    self.tv:setMaxDisToBottomOrTop(120)
		
		if self.countryLabel then
			self.countryLabel:setVisible(false)
		end
		if self.iconBgTab~=nil then
			if SizeOfTable(self.iconBgTab)>0 then
				for k,v in pairs(self.iconBgTab) do
					self.iconBgTab[k]=nil
				end
			end
		end
		self.iconBgTab={}
		if self.countryTv then
			self.bgLayer:removeChild(self.countryTv,true)
			self.countryTv=nil
			
			--[[
			self.tv:setPosition(ccp(30,40))
			self.tv:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-10,self.bgLayer:getContentSize().height-210))
			]]
		end
		for i=1,3 do
			if self.bgSprieTab[i] then
				self.bgSprieTab[i]:setVisible(false)
			end
		end
	end
end

function serverListDialog:ctvEventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		local num=0
		if self:getShowByPage()==true then
			local serverPageList=self:getServerPageList()
			num=SizeOfTable(serverPageList)
		else
			num=SizeOfTable(self.countryTab)
		end
		return num
	elseif fn=="tableCellSizeForIndex" then
	   local tmpSize=CCSizeMake(150,120)
	   return  tmpSize
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()
		if self:getShowByPage()==true then
			local function nilFunc()
	        end
			local normalBg=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),nilFunc)
			normalBg:setContentSize(CCSizeMake(118,94))
			normalBg:ignoreAnchorPointForPosition(false)
			normalBg:setAnchorPoint(ccp(0.5,0.5))
			normalBg:setPosition(ccp(60,60))
			cell:addChild(normalBg)

			local function changeHandler(object,name,tag)
				if self and self.countryTv and self.countryTv:getIsScrolled()==true then
					do return end
				end

				if self.selectPage~=tag then
					PlayEffect(audioCfg.mouseClick)
				
					if self.iconBgTab~=nil then
						for k,v in pairs(self.iconBgTab) do
							if self.iconBgTab[k]~=nil then
								if k==tag then
									self.iconBgTab[k]:setVisible(true)
								else
									self.iconBgTab[k]:setVisible(false)
								end
							end
						end
					end

					self.selectPage=tag
		            self.tv:reloadData()
		            self:doUserHandler()
		        end
			end
			local iconBg=LuaCCSprite:createWithSpriteFrameName("LanguageSelectBtn.png",changeHandler)
		    iconBg:setPosition(ccp(65,60))
		    iconBg:setTag(idx+1)
		    iconBg:setTouchPriority(-(self.layerNum-1)*20-2)
		   	cell:addChild(iconBg,1)
			table.insert(self.iconBgTab,idx+1,iconBg)
			iconBg:setVisible(false)

			local serverPageList=self:getServerPageList()
			local pageNum=SizeOfTable(serverPageList)
			local totalNum=0
			for k,v in pairs(serverPageList) do
				totalNum=totalNum+SizeOfTable(v)
			end
			local minNum=self.perPageNum*(pageNum-(idx+1))+1
			local maxNum=self.perPageNum*(pageNum-(idx+1)+1)
			if totalNum>0 and maxNum>totalNum then
				maxNum=totalNum
			end
			local serverNumStr

			if G_isGermony() == true then -- 德国服务器
				if (idx+1) == pageNum and G_isGermony() == true then --德国服务器并且是法语服务器（只有一页，并且是最后一页）
					minNum = 1
					maxNum = SizeOfTable(serverPageList[pageNum])
					serverNumStr = "FR".." "..minNum.."-"..maxNum
				elseif (idx+1) == 1 then
					minNum=self.perPageNum*(pageNum-(idx+2))+1
					maxNum=self.perPageNum*(pageNum-(idx+2)+1)-self.perPageNum+SizeOfTable(serverPageList[1])
					serverNumStr="EU".." "..minNum.."-"..maxNum
				else
					minNum=self.perPageNum*(pageNum-(idx+2))+1
					maxNum=self.perPageNum*(pageNum-(idx+2)+1)
					serverNumStr="EU".." "..minNum.."-"..maxNum
				end
			elseif G_curPlatName()=="9002002" then -- 3kios
				if (idx+1) == pageNum then
					serverNumStr = "601-727"
				elseif (idx+1) == 1 then
					minNum=self.perPageNum*(pageNum-(idx+2))+128
					maxNum=self.perPageNum*(pageNum-(idx+2)+1)-self.perPageNum+SizeOfTable(serverPageList[1])+127
					serverNumStr=minNum.."-"..maxNum
				else
					minNum=self.perPageNum*(pageNum-(idx+2))+128
					maxNum=self.perPageNum*(pageNum-(idx+2)+1)+127
					serverNumStr=minNum.."-"..maxNum
				end
			else
				serverNumStr=minNum.."-"..maxNum
			end

			local serverNumLb=GetTTFLabel(serverNumStr,G_t11)
		    serverNumLb:setAnchorPoint(ccp(0.5,0.5))
			-- serverNumLb:setColor(G_ColorYellowPro)
			serverNumLb:setPosition(ccp(60,60))
			cell:addChild(serverNumLb,3)

			if self.selectPage==idx+1 then
				iconBg:setVisible(true)
			end
		else
			local countryIcon
			if self.countryTab[idx+1]~=nil then
				countryIcon=platCfg.platCfgLanBtn[self.countryTab[idx+1]]
			end
			if countryIcon==nil or (G_curPlatName()=="9008001" or G_curPlatName()=="9008002" or G_curPlatName()=="9015001" or G_curPlatName()=="9015002" or G_curPlatName()=="9015004") or (G_curPlatName()=="9005001" or G_curPlatName()=="9005002" or G_curPlatName()=="9005047") then
				do return cell end
			end
			if (G_curPlatName()=="9014001" or G_curPlatName()=="9014002"  or G_curPlatName()=="9014005") then
	            countryIcon=platCfg.platCfgLanBtn["in"]
	        end
			local function clickHandler2(tag,object)
				if self and self.countryTv and self.countryTv:getIsScrolled()==true then
					do return end
				end
				PlayEffect(audioCfg.mouseClick)
				--if self.selectedBtn then
					--self.selectedBtn:setScaleX(0.6)
					--end
				if self.iconBgTab~=nil then
					for k,v in pairs(self.iconBgTab) do
						if self.iconBgTab[k]~=nil then
							if k==tag then
								self.iconBgTab[k]:setVisible(true)
							else
								self.iconBgTab[k]:setVisible(false)
							end
						end
					end
				end
				
				local cName=self.countryTab[tag]
				if self.countryLabel then
					local languageStr=platCfg.platCfgLanDesc[cName]
					if languageStr~=nil then
						self.countryLabel:setString(languageStr)
					else
						self.countryLabel:setString(cName)
					end
				end
				self.selectedCountry=cName
	            self.tv:reloadData()
	            self:doUserHandler()
			end
			
			local iconBg=CCSprite:createWithSpriteFrameName("LanguageSelectBtn.png")
		    iconBg:setPosition(ccp(65,60))
		   	cell:addChild(iconBg,1)
			table.insert(self.iconBgTab,idx+1,iconBg)
			iconBg:setVisible(false)
			
			--local buttonItem2=GetButtonItem(countryIcon,countryIcon,countryIcon,clickHandler2,idx+1,self.countryTab[idx+1],30)
			local buttonItem2=GetButtonItem(countryIcon,countryIcon,countryIcon,clickHandler2,idx+1,nil,nil)
		    local buttonMenu2=CCMenu:createWithItem(buttonItem2)
		    buttonMenu2:setPosition(ccp(58,60))
		    buttonMenu2:setTouchPriority(-(self.layerNum-1)*20-2)
		   	cell:addChild(buttonMenu2,2)
			
			if self.countryTab[idx+1]==self.selectedCountry then
				--buttonItem2:setScaleX(0.8)
				--self.selectedBtn=buttonItem2
				iconBg:setVisible(true)
			else
				--buttonItem2:setScaleX(0.6)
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

--切换国家接口
function serverListDialog:changeCountry(name)
	local tag
	if name and self.countryTab then
		for k,v in pairs(self.countryTab) do
			if v==name then
				tag=k
			end
		end
	end
	if tag==nil then
		do return end
	end
	if self.iconBgTab~=nil then
		for k,v in pairs(self.iconBgTab) do
			if self.iconBgTab[k]~=nil then
				if k==tag then
					self.iconBgTab[k]:setVisible(true)
				else
					self.iconBgTab[k]:setVisible(false)
				end
			end
		end
	end
	
	local cName=self.countryTab[tag]
	if cName==nil then
		do return end
	end
	if self.countryLabel then
		local languageStr=platCfg.platCfgLanDesc[cName]
		if languageStr~=nil then
			self.countryLabel:setString(languageStr)
		else
			self.countryLabel:setString(cName)
		end
	end
	self.selectedCountry=cName
    self.tv:reloadData()
    self:doUserHandler()
end

function serverListDialog:doUserHandler()
	
end

function serverListDialog:dispose()
	self.recentLoginTab=nil
	self.allServers=nil
	self.countryTv=nil
	self.selectedCountry=nil
	self.countryTab=nil
	--self.selectedBtn=nil
	self.countryLabel=nil
	self.bgSprieTab=nil
	self.iconBgTab=nil
    self.pageNum=0 --显示的页数
    self.perPageNum=50 --一页显示数量
    self.selectPage=1 --当前选中那一页
    self=nil
end





