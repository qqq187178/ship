buffStateDialog={

}

function buffStateDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.expandIdx={}
    self.layerNum=nil
    self.dialogLayer=nil
    self.bgLayer=nil
    self.closeBtn=nil
    self.bgSize=nil
    self.tv=nil
    self.expandHeight=G_VisibleSize.height-140+102
    self.normalHeight=150
    self.extendSpTag=113
    self.timeLbTab={}
    self.isCloseing=false
    self.buffTab={}
    G_ap("public/activityEnterIcon/activityEnterIcon")
    return nc
end

function buffStateDialog:init(layerNum)
 self.layerNum=layerNum
 base:setWait()
    isfullScreen=true

   local size=CCSizeMake(640,G_VisibleSize.height)

	self.isTouch=false
    self.isUseAmi=true
	if layerNum then
		self.layerNum=layerNum
	else
		self.layerNum=4
	end
	local rect=size
	local function touchHander()

	end

	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("panelBg_2020.png",CCRect(168, 86, 10, 10),touchHander)
	self.dialogLayer=CCLayer:create()
	self.dialogLayer:setBSwallowsTouches(true)
	self.bgLayer=dialogBg
	self.bgSize=size
	self.bgLayer:setContentSize(size)

	local function touchDialog()

	end

	local function close()
		PlayEffect(audioCfg.mouseClick)    
		self:close()
	end
	local closeBtnItem = GetButtonItem("closeBtn_2020.png","closeBtn_Down_2020.png","closeBtn_Down_2020.png",close,nil,nil,nil);
	closeBtnItem:setPosition(0, 0)
	closeBtnItem:setAnchorPoint(CCPointMake(0,0))

	self.closeBtn = CCMenu:createWithItem(closeBtnItem)
	self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-4)
	self.closeBtn:setPosition(ccp(rect.width-closeBtnItem:getContentSize().width,rect.height-closeBtnItem:getContentSize().height))
	self.bgLayer:addChild(self.closeBtn)

	local titleLb=GetTTFLabel(getlocal("gainInformation"),G_t1)
	titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setPosition(ccp(size.width/2,size.height-titleLb:getContentSize().height/2-18))
	dialogBg:addChild(titleLb)
  -- titleLb:setColor(G_mainTitleColor)


	local buygems=playerVoApi:getBuygems()
	if buygems==0 then
		self.isFirstRecharge=true
	elseif buygems>0 then
		self.isFirstRecharge=false
	end

	local function touchLuaSpr()

	end
	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("panelBg.png",CCRect(168, 86, 10, 10),touchLuaSpr);
	touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
	local rect=CCSizeMake(640,960)
	touchDialogBg:setContentSize(rect)
	touchDialogBg:setOpacity(0)
	touchDialogBg:setPosition(getCenterPoint(self.bgLayer))
	self.bgLayer:addChild(touchDialogBg,1);
	
	self.bgLayer:setPosition(getCenterPoint(sceneGame))

        
        self:upgradeTab()

        self:initTableView()
        self.bgLayer:setPosition(CCPointMake(G_VisibleSize.width/2,-self.bgLayer:getContentSize().height))
        sceneGame:addChild(self.bgLayer,self.layerNum)

    self:show()



	--return self.bgLayer
end

function buffStateDialog:upgradeTab()
        self.buffTab={}
        require "luascript/script/config/gameconfig/buffCfg"
        for k,v in pairs(buffCfg) do
            -- if platCfg.platCfgBMImage[G_curPlatName()]~=nil  then
            --     if k~=2 and k~=3 then
            --         local tem=v
            --         self.buffTab[k]=tem
            --     end
            -- else
                local tem=v
                self.buffTab[k]=tem
            -- end
        end
        
        
        for k,v in pairs(useItemSlotVoApi:getAllSlots()) do
        	if propCfg["p"..v.id].buffType==10 then
        	   local tb={ sid="10", name="buffDes10", icon="Icon_precisionIncreased1.png",propId="9",buyId=nil,time="0",type=10}
        	   table.insert(self.buffTab,tb)
        	elseif propCfg["p"..v.id].buffType==11 then
        	   local tb={ sid="11", name="buffDes11", icon="Icon_dodgeIncrease1.png",propId="9",buyId=nil,time="0",type=11}
        	   table.insert(self.buffTab,tb)
        	elseif propCfg["p"..v.id].buffType==12 then
        	   local tb={ sid="12", name="buffDes12", icon="Icon_crit1.png",propId="9",buyId=nil,time="0",type=12}
        	   table.insert(self.buffTab,tb)
        	elseif propCfg["p"..v.id].buffType==13 then
        	   local tb={ sid="13", name="buffDes13", icon="Icon_armoredIncrease1.png",propId="9",buyId=nil,time="0",type=13}
        	   table.insert(self.buffTab,tb)
        	end
        end



        for k,v in pairs(self.buffTab) do
            local propId=tonumber(v.propId)
            local buffTb=useItemSlotVoApi:getAllSlots()
            for i,j in pairs(buffTb) do
               local ppid = "p"..i
               if propCfg[ppid].buffType==v.type then
                   propId=i
                   break
               end
            end

            local timeStr=useItemSlotVoApi:getLeftTimeById(tonumber(propId))
            if timeStr==nil then
                timeStr=0
            end
            v.time=timeStr
        end
        local tab0={}
        require("luascript/script/game/gamemodel/activity/acSjhx2VoApi")
        local vo = acShjx2VoApi:getAcVo()
        if vo and vo.ab and vo.buffTime and vo.buffTime > base.serverTime then
            local buff = {}
            buff.buyId = vo.ab[2]*100
            buff.name = "buff_name_"..vo.ab[1]
            buff.type=9999
            buff.time = vo.buffTime
            buff.propId = 9999
            buff.icon = "new_ac_sjhx_enterIcon.png"
            buff.sid = 0
            table.insert(tab0,buff)
        end
       
        if poseidonVoApi:isOpen2() then
            local buffData = poseidonVoApi:getPoseidonBuff()
            if buffData then
                for k, v in pairs(buffData) do
                    table.insert(tab0,v)
                end
            end
        end

        require("luascript/script/game/gamemodel/seaDrillWar/seaDrillWarVoApi")
        if seaDrillWarVoApi:getData("buff") ~= nil then
            for k,v in pairs(seaDrillWarVoApi:getData("buff")) do
                local buff = {}
                buff.buyId = v[3]
                if k == "b3" then
                    buff.buyId = v[3]*100
                end
                buff.name = "buff_name_"..k
                buff.type = 10000+tonumber(string.sub(k,2))
                buff.time = v[2]
                buff.propId = 10000+tonumber(string.sub(k,2))
                buff.icon = "seaDrillWar_buff"..string.sub(k,2).."_"..buff.buyId..".png"
                buff.sid = 0
                if buff.time > base.serverTime then
                    table.insert(tab0,buff)
                end
            end
        end

        local tab1={}
        local tab2={}
        for k,v in pairs(self.buffTab) do
            if v.time>0 then
                local tem=v
                table.insert(tab1,tem)
            else
                local tem=v
                table.insert(tab2,tem)
            end
        end
        table.sort(tab1,function(a,b) return tonumber(a.sid)<tonumber(b.sid) end)
        table.sort(tab2,function(a,b) return tonumber(a.sid)<tonumber(b.sid) end)
        self.buffTab={}
        self.buff1Num = 0
        for k,v in pairs(tab0) do
            table.insert(self.buffTab,v)
            self.buff1Num = self.buff1Num + 1
        end
        for k,v in pairs(tab1) do
            table.insert(self.buffTab,v)
            self.buff1Num = self.buff1Num + 1
        end
        for k,v in pairs(tab2) do
            table.insert(self.buffTab,v)
            self.buff1Num = self.buff1Num + 1
        end

        self.platWarRankBuff = platWarVoApi:getRankBuffData()
        self.buff2Num = SizeOfTable(self.platWarRankBuff)

        self:closeAllCell()
end
function buffStateDialog:closeAllCell()
    local tab={1001,1002,1003,1004,1005,1006,1007,1008,1009,1010,1011,1012,1013,1014}
    for k,v in pairs(tab) do
        if self.expandIdx["k"..(v-1000)]~=nil then
            self.expandIdx["k"..(v-1000)]=nil
            self.tv:closeByCellIndex(v-1000,self.expandHeight)
        end
    end

end




--设置对话框里的tableView
function buffStateDialog:initTableView()
    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
 self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,self.bgLayer:getContentSize().height-105),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(10,10))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)
    base:addNeedRefresh(self)

end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function buffStateDialog:eventHandler(handler,fn,idx,cel)
   if fn=="numberOfCellsInTableView" then
       return self.buff1Num + self.buff2Num
   elseif fn=="tableCellSizeForIndex" then
       local tmpSize

       if self.expandIdx["k"..idx]~=nil then
          tmpSize=CCSizeMake(self.bgLayer:getContentSize().width-20,self.expandHeight)
       else
          tmpSize=CCSizeMake(self.bgLayer:getContentSize().width-20,self.normalHeight)
       end

       return  tmpSize
   elseif fn=="tableCellAtIndex" then
       
        local cell=CCTableViewCell:new()
        cell:autorelease()

        if self.buff2Num > 0 and idx < self.buff2Num then

            cell:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-20, self.normalHeight))
            
            local headerSprie =LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_item_bg.png",CCRect(25, 25, 5, 5),function()end)
            headerSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-20, self.normalHeight-4))
            headerSprie:ignoreAnchorPointForPosition(false);
            headerSprie:setAnchorPoint(ccp(0,0));
            headerSprie:setTag(1000+idx)
            headerSprie:setIsSallow(false)
            headerSprie:setTouchPriority(-(self.layerNum-1)*20-2)
            headerSprie:setPosition(ccp(0,cell:getContentSize().height-headerSprie:getContentSize().height));
            cell:addChild(headerSprie)

            local cellIdx = idx + 1
            local cellData = self.platWarRankBuff[cellIdx]

            local iconSp=CCSprite:createWithSpriteFrameName(cellData.icon)
            iconSp:setAnchorPoint(ccp(0,0.5))
            iconSp:setPosition(ccp(10,headerSprie:getContentSize().height/2))
            headerSprie:addChild(iconSp)

            local desLb=GetTTFLabelWrap(cellData.name,G_getLS(G_t5, 18),CCSizeMake(400,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            desLb:setPosition(125,headerSprie:getContentSize().height/2);
            desLb:setAnchorPoint(ccp(0,0.5));
            headerSprie:addChild(desLb,2)
            desLb:setPositionY(headerSprie:getContentSize().height*3/4)

            local timeSp = CCSprite:createWithSpriteFrameName("IconTimeNew.png");
            timeSp:setAnchorPoint(ccp(0,0.5));
            timeSp:setPosition(125,40)
            headerSprie:addChild(timeSp,2)

            local iconSpBg=CCSprite:createWithSpriteFrameName("TimeBg.png")
            iconSpBg:setAnchorPoint(ccp(0,0.5))
            iconSpBg:setPosition(ccp(175,40))
            headerSprie:addChild(iconSpBg)

            local timeLb=GetTTFLabel(GetTimeForItemStrState(cellData.time - base.serverTime),G_textSize)
            timeLb:setPosition(iconSpBg:getContentSize().width/2,iconSpBg:getContentSize().height/2)
            timeLb:setAnchorPoint(ccp(0.5,0.5));
            timeLb:setColor(G_ColorYellow)
            iconSpBg:addChild(timeLb,2)
            timeLb.timeTmp = cellData.time
            self.timeLbTab["platwar_"..cellIdx]=timeLb
            
        else
            self:loadCCTableViewCell(cell, idx)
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
--点击了cell或cell上某个按钮
function buffStateDialog:cellClick(idx)
 if self.tv==nil then
    do
        return
    end
 end
    if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
        PlayEffect(audioCfg.mouseClick)
        if self.expandIdx["k"..(idx-1000)]==nil and (idx - 1000) > (self.buff2Num - 1) then
                self.expandIdx["k"..(idx-1000)]=idx-1000
                self.tv:openByCellIndex(idx-1000,self.normalHeight)
        else
            self.expandIdx["k"..(idx-1000)]=nil
            self.tv:closeByCellIndex(idx-1000,self.expandHeight)
        end
    end
end

function buffStateDialog:getCellIdx(idx)
    local cellIdx = idx
    if self.buff2Num > 0 then
        cellIdx = idx - self.buff2Num
    end
    return cellIdx
end
--创建或刷新CCTableViewCell
function buffStateDialog:loadCCTableViewCell(cell,idx,refresh)
    local expanded=false
       if self.expandIdx["k"..idx]==nil then
             expanded=false
       else
             expanded=true
       end
       if expanded then
            cell:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-20, self.expandHeight))
       else
            cell:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-20, self.normalHeight))
       end
       local function cellClick(hd,fn,idx)
            -- 0604添加tv拖动判断
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                local cellIdx = self:getCellIdx(idx - 1000 + 1)
             	if self.buffTab[cellIdx].type>=10 then
             		do return end
             	end
                return self:cellClick(idx)
            end
       end
       local headerSprie =LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_item_bg.png",CCRect(25, 25, 5, 5),cellClick)
       headerSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-20, self.normalHeight-4))
       headerSprie:ignoreAnchorPointForPosition(false);
       headerSprie:setAnchorPoint(ccp(0,0));
       headerSprie:setTag(1000+idx)
       headerSprie:setIsSallow(false)
       headerSprie:setTouchPriority(-(self.layerNum-1)*20-2)
       headerSprie:setPosition(ccp(0,cell:getContentSize().height-headerSprie:getContentSize().height));
       cell:addChild(headerSprie)
       
        local cellIdx = self:getCellIdx(idx + 1)
        local cellData = self.buffTab[cellIdx]
       
       local iconSp=CCSprite:createWithSpriteFrameName(cellData.icon)
       iconSp:setAnchorPoint(ccp(0,0.5))
       iconSp:setPosition(ccp(10,headerSprie:getContentSize().height/2))
       headerSprie:addChild(iconSp)

       local propId=tonumber(cellData.propId)
       local buffTb=useItemSlotVoApi:getAllSlots()
       for k,v in pairs(buffTb) do
          local ppid = "p"..k
          if propCfg[ppid].buffType==cellData.type then
              propId=k
              break
          end
       end
       local valueStr = ""
       if propId and propCfg["p"..propId] and propCfg["p"..propId].buffValue~=nil then
          valueStr=propCfg["p"..propId].buffValue.."%%"
       end
       local valueStr2 = ""
       if cellData.type == 9999 then
        valueStr=cellData.buyId
        valueStr2=cellData.buyId
       end
     
       if cellData.type >= 10000 and cellData.type <= 10200 then
        valueStr=cellData.buyId
        valueStr2=cellData.buyId
       end
       local labelSize = CCSize(30*15-10, 0);
       local desLb=GetTTFLabelWrap(getlocal(cellData.name,{valueStr},{valueStr2}),G_getLS(G_t5, 18),labelSize,kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
       desLb:setPosition(125,headerSprie:getContentSize().height/2);
       desLb:setAnchorPoint(ccp(0,0.5));
       headerSprie:addChild(desLb,2)
       
       --local propId=tonumber(self.buffTab[idx+1].propId)

       local timeStr=useItemSlotVoApi:getLeftTimeById(propId)
       if cellData.type == 9999 then
        local vo = acShjx2VoApi:getAcVo()
        timeStr = vo.buffTime - base.serverTime
       end
       
       if cellData.type >= 9001 and cellData.type <= 9006 then
        timeStr = cellData.time - base.serverTime
       end
      
       if cellData.type >= 10000 and cellData.type <= 10200 then
        timeStr = cellData.time - base.serverTime
       end

       if timeStr~=nil then

            desLb:setPositionY(headerSprie:getContentSize().height*3/4)

            local timeSp = CCSprite:createWithSpriteFrameName("IconTimeNew.png");
            timeSp:setAnchorPoint(ccp(0,0.5));
            timeSp:setPosition(125,40)
            headerSprie:addChild(timeSp,2)

           local iconSpBg=CCSprite:createWithSpriteFrameName("TimeBg.png")
           iconSpBg:setAnchorPoint(ccp(0,0.5))
           iconSpBg:setPosition(ccp(175,40))
           headerSprie:addChild(iconSpBg)
           
           local timeLb=GetTTFLabel(GetTimeForItemStrState(timeStr),G_textSize)
           timeLb:setPosition(iconSpBg:getContentSize().width/2,iconSpBg:getContentSize().height/2)
           timeLb:setAnchorPoint(ccp(0.5,0.5));
           timeLb:setColor(G_ColorYellow)
           iconSpBg:addChild(timeLb,2)
           if cellData.type >= 10000 and cellData.type <= 10200 then
            timeLb.timeTmp = cellData.time
           end
           if cellData.type >= 9000 and cellData.type <= 9006 then
            timeLb.timeTmp = cellData.time
           end
           self.timeLbTab[propId]=timeLb
       end

       local btn
       if cellData.type<10 then

	       if expanded==false then
	           btn=CCSprite:createWithSpriteFrameName("newUI_moreBtn.png")
	       else
	           btn=CCSprite:createWithSpriteFrameName("newUI_lessBtn.png")
	       end
	       btn:setAnchorPoint(ccp(0,0))
	       btn:setPosition(ccp(headerSprie:getContentSize().width-10-btn:getContentSize().width,5))
	       headerSprie:addChild(btn)
	       btn:setTag(self.extendSpTag)

       end

       
       if expanded==true then --显示展开信息
       
          local function touchHander()
          
          end
            local exBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
            exBg:setAnchorPoint(ccp(0,0))
            exBg:setContentSize(CCSize(headerSprie:getContentSize().width-10,self.expandHeight-self.normalHeight))
            exBg:setPosition(ccp(5,0))
            exBg:setTag(2)
            cell:addChild(exBg)
   local heightExBg=exBg:getContentSize().height
    local btype=Split(cellData.buyId,",")
    for k,v in pairs(btype) do
        self:exbgCellForId(tonumber(v),exBg,heightExBg-200*k)
    end
       
       end

end

function buffStateDialog:exbgCellForId(id,parent,m_height)
    
     local pid="p"..id
     local lbName=GetTTFLabelWrap(getlocal(propCfg[pid].name),G_t5,CCSizeMake(26*12,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
     lbName:setPosition(150-10,160+m_height)
     lbName:setAnchorPoint(ccp(0,0.5));
     parent:addChild(lbName,2)
     lbName:setColor(G_textColor)
     
     local lbNum=GetTTFLabel(getlocal("propHave")..bagVoApi:getItemNumId(id),G_t6)
     lbNum:setPosition(530,23+m_height+10)
     lbNum:setAnchorPoint(ccp(0.5,0.5));
     parent:addChild(lbNum,2)
     
     local sprite = CCSprite:createWithSpriteFrameName(propCfg[pid].icon);
     sprite:setAnchorPoint(ccp(0,0.5));
     sprite:setPosition(20,120+m_height)
     parent:addChild(sprite,2)
     
     local labelSize = CCSize(300-10, 0);
     local textSize=G_textSize
     if G_isLongLanguage() then
        textSize=18
     end
     local lbDescription=GetTTFLabelWrap(getlocal(propCfg[pid].description),G_t6,labelSize,kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
     lbDescription:setPosition(130+10,80+m_height)
     lbDescription:setAnchorPoint(ccp(0,0.5));
     parent:addChild(lbDescription,2)
     
      local gemIcon=CCSprite:createWithSpriteFrameName("IconGold.png");
      gemIcon:setPosition(ccp(510,50+m_height+110));
      parent:addChild(gemIcon,2)

     local lbPrice=GetTTFLabel(propCfg[pid].gemCost,G_t6)
     lbPrice:setPosition(gemIcon:getPositionX()+30,gemIcon:getPositionY())
     lbPrice:setAnchorPoint(ccp(0,0.5));
     parent:addChild(lbPrice,2)

      local lineSprite = LuaCCScale9Sprite:createWithSpriteFrameName("new_small_line.png", CCRect(9, 0, 2, 2), function()end)
      lineSprite:setContentSize(CCSizeMake(parent:getContentSize().width - 30, lineSprite:getContentSize().height+2))
      lineSprite:setPosition(parent:getContentSize().width / 2, m_height)
      parent:addChild(lineSprite,2)
           
    if bagVoApi:getItemNumId(id)>0 then
        function touch1()
            -- 0604添加tv拖动判断
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)

                if self:useBuffItem(id)>0 then
                    do
                        return
                    end
                end
                
                if id==10 then
                    
                
                end
                if id==15 or id==16 or id==14 or id==45 or id==46 then
                    if playerVoApi:getPlayerLevel()<3 then
                        smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("needRoleLevel",{3}),nil,self.layerNum+1) 
                        do return end
                    end
                end
                local function usePropHandler()
                    local function callbackUseProc(fn,data)
                        local ret,sData = base:checkServerData(data)
                        if ret==true then
                            --统计使用物品
                            statisticsHelper:useItem(pid,1)
                            if id==14 or id==45 or id==46 then
                                G_addSelfProtectHandler(sData)
                            end
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("use_prop_success",{getlocal(propCfg[pid].name)}),28)
                            self:upgradeTab()
                            self.tv:reloadData()
                        end
                    end
                    socketHelper:useProc(id,nil,callbackUseProc)
                end
                if id==14 or id==45 or id==46 then
                    -- 海域战争保护罩失效提示
                    if playerVoApi:getPlayerLevel()>allianceDomainVoApi:getBaseLevelForAttackFly() and allianceDomainVoApi:checkUserCanAttackFly(playerVoApi:getPlayerLevel(),playerVoApi:getPlayerAname(),playerVoApi:getMapX(),playerVoApi:getMapY())==true then
                        local function onConfirm()
                            usePropHandler()
                        end
                        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("allianceDomain_war_use_protect_prompt"),nil,self.layerNum+1)
                    else
                        usePropHandler() 
                    end
                else
                    usePropHandler()
                end
            end
        end
        local menuItem1 = GetButtonItem("common_cb_btn.png","common_cb_btnDown.png","common_cb_btnDown.png",touch1,11,getlocal("use"),G_getLS(20,16))
        local menu1 = CCMenu:createWithItem(menuItem1);
        menu1:setPosition(ccp(525,40+m_height+60));
        menu1:setTouchPriority(-(self.layerNum-1)*20-2);
        parent:addChild(menu1,3);
    else
        local function touch1()
            -- 0604添加tv拖动判断
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                end
                if id==15 or id==16 or id==14 or id==45 or id==46 then
                    if playerVoApi:getPlayerLevel()<3 then
                        smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("needRoleLevel",{3}),nil,self.layerNum+1) 
                        do return end
                    end
                end
                local  function touchBuy()
                    -- 0604添加tv拖动判断
                    if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                        if G_checkClickEnable()==false then
                            do
                                return
                            end
                        end
                        local function callbackUseProc(fn,data)
                            --local retTb=OBJDEF:decode(data)
                            local ret,sData = base:checkServerData(data)
                            if ret==true then
                                --统计购买物品
                                statisticsHelper:buyItem(pid,propCfg[pid].gemCost,1,propCfg[pid].gemCost)
                               --统计使用物品
                                statisticsHelper:useItem(pid,1)
                                if id==14 or id==45 or id==46 then
                                    G_addSelfProtectHandler(sData)
                                end
                                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("use_prop_success",{getlocal(propCfg[pid].name)}),28)
                                self:upgradeTab()
                                self.tv:reloadData()
                            end
                        end
                        socketHelper:useProc(id,1,callbackUseProc)
                    end
                end
                
                local function buyGems()
                    -- 0604添加tv拖动判断
                    if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                        if G_checkClickEnable()==false then
                            do
                                return
                            end
                        end
                        vipVoApi:showRechargeDialog(self.layerNum+1)
                    end
                end
                if playerVo.gems<tonumber(propCfg[pid].gemCost) then
                    local num=tonumber(propCfg[pid].gemCost)-playerVo.gems
                    local smallD=smallDialog:new()
                    smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyGems,getlocal("dialog_title_prompt"),getlocal("gemNotEnough",{tonumber(propCfg[pid].gemCost),playerVo.gems,num}),nil,self.layerNum+1)
                else
                    if self:useBuffItem(id)>0 then
                        do
                            return
                        end
                    end
                    local smallD=smallDialog:new()
                    smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),touchBuy,getlocal("dialog_title_prompt"),getlocal("prop_buy_tip",{propCfg[pid].gemCost,getlocal(propCfg[pid].name)}),nil,self.layerNum+1)
                end
            end
        end
        local menuItem1 = GetButtonItem("common_cy_btn.png","common_cy_btnDown.png","common_cy_btnDown.png",touch1,11,getlocal("buyAndUse"),G_getLS(20,16))
        local menu1 = CCMenu:createWithItem(menuItem1);
        menu1:setPosition(ccp(525,40+m_height+60));
        menu1:setTouchPriority(-(self.layerNum-1)*20-2);
        parent:addChild(menu1,3);
    end
end



function buffStateDialog:tick()
    local function refreshTv()
        self.timeLbTab={}
        self:upgradeTab()
        self.tv:reloadData()
    end
    for k,v in pairs(self.timeLbTab) do
        local timeLb=v
        timeLb=tolua.cast(timeLb,"CCLabelTTF")
        local timeStr
        if k >= 10000 then
            print(v.timeTmp)
        end
        if v.timeTmp then
            if (v.timeTmp - base.serverTime) < 0 then
                refreshTv()
                do return end
            else
                timeStr = v.timeTmp - base.serverTime
            end
        else
            if useItemSlotVoApi:getLeftTimeById(k)==nil and k ~= 9999 then
                refreshTv()
                do return end
            else
                if k == 9999 then
                    local vo = acShjx2VoApi:getAcVo()
                    timeStr = vo.buffTime - base.serverTime
                    if timeStr <= 0 then
                        refreshTv()
                        do return end
                    end
                else
                    timeStr=useItemSlotVoApi:getLeftTimeById(k)
                end
            end
        end
        timeLb:setString(GetTimeForItemStrState(timeStr))
    end
end
function buffStateDialog:close()
  if self.isCloseing==true then
        do return end
    end
    if self.isCloseing==false then
        self.isCloseing=true
    end

    if hasAnim==nil then
        hasAnim=true
    end
    base.allShowedCommonDialog=base.allShowedCommonDialog-1
    for k,v in pairs(base.commonDialogOpened_WeakTb) do
         if v==self then
             v=nil
             base.commonDialogOpened_WeakTb[k]=nil
         end
    end
    if base.allShowedCommonDialog<0 then
        base.allShowedCommonDialog=0
    end
    local function realClose()
        return self:realClose()
    end
    if base.allShowedCommonDialog==0 and storyScene.isShowed==false then
                if portScene.clayer~=nil then
                    if sceneController.curIndex==0 then
                        portScene:setShow()
                    elseif sceneController.curIndex==1 then
                        mainLandScene:setShow()
                    elseif sceneController.curIndex==2 then
                        worldScene:setShow()
                    end
                    mainUI:setShow()
                end
    end
     base:removeFromNeedRefresh(self) --停止刷新
   local fc= CCCallFunc:create(realClose)
   local moveTo=CCMoveTo:create((hasAnim==true and 0.3 or 0),CCPointMake(G_VisibleSize.width/2,-self.bgLayer:getContentSize().height))
   local acArr=CCArray:create()
   acArr:addObject(moveTo)
   acArr:addObject(fc)
   local seq=CCSequence:create(acArr)
   self.bgLayer:runAction(seq)

end

function buffStateDialog:useBuffItem(id)
  local isEnabledUse = 0 --1:已经有小的 覆盖使用 2:已有大的 不能使用 0:直接使用
  local pid = "p"..id
  local buffTb=useItemSlotVoApi:getAllSlots()
  for k,v in pairs(buffTb) do
    local ppid = "p"..k
    if propCfg[ppid].buffType~=nil and propCfg[ppid].buffType<6 and propCfg[pid].buffType==6 then
       if propCfg[ppid].buffLevel<propCfg[pid].buffLevel then
          isEnabledUse=1
          break
       elseif propCfg[ppid].buffLevel>propCfg[pid].buffLevel then
          isEnabledUse=3
          break
       end
    elseif propCfg[ppid].buffType ~=nil and propCfg[ppid].buffType==propCfg[pid].buffType then
       if propCfg[ppid].buffLevel<propCfg[pid].buffLevel then
          isEnabledUse=1
          break
       elseif propCfg[ppid].buffLevel>propCfg[pid].buffLevel then
          isEnabledUse=2
          break
       end
    end
  end

  if isEnabledUse==1 then
     local function sure()
       local function callbackUseProc1(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                local nameStr=getlocal(propCfg[pid].name)
                local str = getlocal("use_prop_success",{nameStr})
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),str,28)
            end

       end
       socketHelper:useProc(id,nil,callbackUseProc1,1)
     end
     smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sure,getlocal("dialog_title_prompt"),getlocal("sureUseItem1"),nil,self.layerNum+1)


  elseif isEnabledUse==2 then
     local function sure()
       
     end
     smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("sureUseItem2"),nil,self.layerNum + 1)
  elseif isEnabledUse==3 then
     local str=""
     local keyTb={"metal","oil","silicon","uranium","money"}
     for k,v in pairs(buffTb) do
       local ppid = "p"..k
       if propCfg[ppid].buffType<6 then 
          str=str..getlocal(keyTb[propCfg[ppid].buffType])
       end
     end
     local function sure()
       
     end
     smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("sureUseItem3",{str}),nil,self.layerNum + 1)

  end
  return isEnabledUse


end


function buffStateDialog:realClose()

    self.bgLayer:removeFromParentAndCleanup(true)
    self:dispose()

end
--显示面板,加效果
function buffStateDialog:show()
   local moveTo=CCMoveTo:create(0.3,CCPointMake(G_VisibleSize.width/2,G_VisibleSize.height/2))
   local function callBack()
        if portScene.clayer~=nil then
            if sceneController.curIndex==0 then
                portScene:setHide()
            elseif sceneController.curIndex==1 then
                mainLandScene:setHide()
            elseif sceneController.curIndex==2 then
                worldScene:setHide()
            end
            
          
            mainUI:setHide()
            --self:getDataByType() --只有Email使用这个方法
        end
       base:cancleWait()
   end
   base.allShowedCommonDialog=base.allShowedCommonDialog+1
   table.insert(base.commonDialogOpened_WeakTb,self)
   local callFunc=CCCallFunc:create(callBack)
   local seq=CCSequence:createWithTwoActions(moveTo,callFunc)
   self.bgLayer:runAction(seq)
end
function buffStateDialog:dispose()
    G_rp("public/activityEnterIcon/activityEnterIcon")
    self.expandIdx=nil
    self.layerNum=nil
    self.dialogLayer=nil
    self.bgLayer=nil
    self.closeBtn=nil
    self.bgSize=nil
    self.tv=nil
    self.expandHeight=nil
    self.normalHeight=nil
    self.extendSpTag=nil
    self.timeLbTab=nil
  self.buffTab=nil
    base:removeFromNeedRefresh(self) --停止刷新
    self=nil
end
