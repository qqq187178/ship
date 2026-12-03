acHhzfSetTroopTab4={}
function acHhzfSetTroopTab4:new(targetInfo)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	
	return nc
end

function acHhzfSetTroopTab4:init(layerNum,parent,canRefresh)
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent = parent

	self.canRefresh = canRefresh
	-- local vo = acHhzfVoApi:getAcVo()
 --    local fightState = acHhzfVoApi:curFightState()
 --    local troopsTb = vo.tinfo and vo.tinfo.troops
 --    print("initewfrdf....")
 --    G_dayin(troopsTb and troopsTb or {})
 --    if troopsTb==nil or troopsTb[1]==nil or troopsTb[2]==nil or troopsTb[3]==nil or SizeOfTable(troopsTb[1])==0 or SizeOfTable(troopsTb[2])==0 or SizeOfTable(troopsTb[3])==0 then
 --        -- if fightState==1 or fightState==2 or fightState==3 then
 --        --     G_addWrapLb(self.bgLayer, ccp(20, G_SH*0.4), getlocal("ac_hhzf_troops_no_troop2"), G_getLS(25,22), 600, {anchorCcp=ccp(0, 0.5),lbType="center", fColor=G_ColorRed})
 --            self.canRefresh = false
 --            -- return self.bgLayer
 --        -- end
 --    end

    self:refreshUI()
    return self.bgLayer

end

function acHhzfSetTroopTab4:refreshUI()
	-- if self.canRefresh~=true then
	-- 	return
	-- end
	
	if self.taskNode and  G_isNull(self.taskNode) == false then
        self.taskNode:removeFromParentAndCleanup(true)
        self.taskNode = nil
    end
    local fightState = acHhzfVoApi:curFightState()
    print("woqu....", self.canRefresh, fightState)
    if self.canRefresh~=true and (fightState==1 or fightState==2 or fightState==3) then
        G_addWrapLb(self.bgLayer, ccp(20, G_SH*0.4), getlocal("ac_hhzf_troops_no_troop2"), G_getLS(25,22), 600, {anchorCcp=ccp(0, 0.5),lbType="center", fColor=G_ColorRed})
        return self.bgLayer
    end

    local taskNode = CCNode:create()
    taskNode:setAnchorPoint(ccp(0,0))
    taskNode:setPosition(ccp(0,0))
    taskNode:setContentSize(CCSizeMake(G_SW, G_SH))
    self.taskNode = taskNode
    self.bgLayer:addChild(taskNode,10)

    if acHhzfVoApi:shipIsSetFull()==false then
        G_addWrapLb(self.taskNode, ccp(20, G_SH*0.4), getlocal("ac_hhzf_troops_tips8"), G_getLS(25,22), 600, {anchorCcp=ccp(0, 0.5),lbType="center", fColor=G_ColorRed})
        return
    end

    -- local canSet = nil
    -- local vo = acHhzfVoApi:getAcVo()
    -- local fightState = acHhzfVoApi:curFightState()
    -- local troopsTb = vo.tinfo and vo.tinfo.troops
    -- if troopsTb==nil or troopsTb[1]==nil or troopsTb[2]==nil or troopsTb[3]==nil or SizeOfTable(troopsTb[1])==0 or SizeOfTable(troopsTb[2])==0 or SizeOfTable(troopsTb[3])==0 then
    --     if fightState==1 or fightState==2 or fightState==3 or fightState==4 then
    --         G_addWrapLb(self.taskNode, ccp(20, G_SH*0.4), getlocal("ac_hhzf_troops_no_troop2"), G_getLS(25,22), 600, {anchorCcp=ccp(0, 0.5),lbType="center", fColor=G_ColorRed})
    --         return
    --     end
    -- end

    local ty = G_SH-160
    local cfg = acHhzfVoApi:getCfg()
    G_addWrapLb(self.taskNode, ccp(10, ty), getlocal("ac_hhzf_troops_tips10",{cfg.exchangeRate}), G_getLS(20,18), G_SW-20, {anchorCcp=ccp(0, 0.5), lbType="center"}) 

    self.tv_funTb = {}
    ty = ty - 30
    self.troopsTb = acHhzfVoApi:getTroops4Tb()
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(tvCallBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW, ty-100),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    self.tv:setPosition(ccp(0,100))
    self.taskNode:addChild(self.tv,5)

    local function maxFun()
        for k,v in pairs(self.tv_funTb) do
        	v.setNumFun(999999999)
        end
    end
    G_addBtn(self.taskNode, self.layerNum, ccp(G_SW*0.25, 80), getlocal("ac_hhzf_troops_btn_setMax"), "newUI_btn6.png", "newUI_btn6.png", maxFun, {anchorCcp=ccp(0.5,1), touchNum=3})

    local function saveFun()
    	local costTanks = {}
    	for k,v in pairs(self.tv_funTb) do
    		local setNum = math.floor(v:getNumFun())
    		if setNum > 0 then
    			table.insert(costTanks, {v.shipId, setNum*cfg.exchangeRate})
    		end
    	end

    	if SizeOfTable(costTanks)<1 then
    		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_hhzf_troops_tab4_save_tips"),30)
    		return
    	end

        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data then
                acHhzfVoApi:updateSpecialData(sData.data)
                -- self.troopsTb = acHhzfVoApi:getTroops4Tb()
                -- self.tv_funTb = {}
                -- self.tv:reloadData()
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("save_success"),30)
                self.parent:close()
            end
        end
        local function saveCallback()
        	socketHelper:seawar_reserve(costTanks, realSwitchSubTab)
        end

        smallDialog:showWorldWarCostTanksDialog("PanelHeaderPopup.png",CCSizeMake(550,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,self.layerNum+2,saveCallback,costTanks,G_FIGHT_TYPE_hhzf1)
    end
    G_addBtn(self.taskNode, self.layerNum, ccp(G_SW*0.75, 80), getlocal("collect_border_save"), "newUI_btn4.png", "newUI_btn4.png", saveFun, {anchorCcp=ccp(0.5,1), touchNum=3})
end

function acHhzfSetTroopTab4:eventHandler(handler,fn,idx,cel)
    local cfg = acHhzfVoApi:getCfg()
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(self.troopsTb)
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(G_SW, 175)
    elseif fn=="tableCellAtIndex" then

        local cell=CCTableViewCell:new()
        cell:autorelease()

        local shipKey = tonumber(RemoveFirstChar(self.troopsTb[idx+1].key))
        local shipNum = self.troopsTb[idx+1].num
        local ix = 80
        local cellBkg = G_addSp(cell, ccp(G_SW*0.5, 173), "ac_hhzf_troops_cell_bkg.png", {anchorCcp=ccp(0.5, 1)})
        local cw = G_getW(cellBkg)
        local ch = G_getH(cellBkg)
        local cfg = acHhzfVoApi:getCfg()
        
        local iconHeight = 100
        local sprite = tankVoApi:getFleetPicSp(shipKey,touch,4,true,nil,nil,nil,{showSkill=1,skillX=29,skillY=iconHeight-65})
        sprite:setAnchorPoint(ccp(0.5, 0.5))
        sprite:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
        sprite:setScale(iconHeight/sprite:getContentSize().height)
        sprite:setPosition(ix,102)
        cell:addChild(sprite, 2)

        local shipNameLb = G_addWrapLb(cellBkg, ccp(ix-ix*1.9*0.5, 26), getlocal(tankCfg[shipKey].name), G_getLS(18,16), ix*1.9, {anchorCcp=ccp(0, 0.5),lbType="center",fColor=ccc3(101,227,254)})

        local function showInfoHandler(hd, fn, idx)
            if self.tv and self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                if G_checkClickEnable() == false then
                    do return end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                require "luascript/script/componet/tankInfoDialog"
                tankInfoDialog:create(nil, shipKey, self.layerNum + 1)
            end
        end
        local tipItem = GetButtonItem("BtnInfor.png", "BtnInfor_Down.png", "BtnInfor_Down.png", showInfoHandler)
        tipItem:setScale(0.85/sprite:getScale())
        tipItem:setAnchorPoint(ccp(0.5,0.5))
        tipItem:setPosition(0,sprite:getContentSize().height)
        local tipMenu = CCMenu:createWithItem(tipItem)
        tipMenu:setPosition(0,0)
        tipMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
        sprite:addChild(tipMenu, 5)

        local hasNum = tankVoApi:getAllTanks()[shipKey] and tankVoApi:getAllTanks()[shipKey][1] or 0
        local maxNum = math.min(9999, hasNum)
        local hasLb = G_addLb(cellBkg, ccp(cw-10, ch-15), getlocal("ac_hhzf_troops_tab4_lb1", {hasNum}), 20, {anchorCcp=ccp(1, 0.5)})
        local exchangeLb1 = G_addLb(cellBkg, ccp(iconHeight+35, ch-50), getlocal("ac_hhzf_troops_tab4_lb2", {math.abs(shipNum)*cfg.exchangeRate}), 20, {anchorCcp=ccp(0, 0.5)})
        local exchangeLb2 = G_addLb(cellBkg, ccp(G_getPx(exchangeLb1)+G_getW(exchangeLb1)+2, G_getPy(exchangeLb1)), "", 20, {anchorCcp=ccp(0, 0.5), fColor=G_ColorEquipGreen})

        if shipNum<0 then
        	G_addWrapLb(cellBkg, ccp(G_getPx(exchangeLb1), ch*0.4), getlocal("ac_hhzf_troops_tab4_lb3"), 20, cw-ix*2-30, {anchorCcp=ccp(0, 0.5),lbType="center",fColor=G_ColorRed})
        else
		    local slider
		    local sy=66
		    local moveX = 188
        	local lbBkg=G_addSp(cell, ccp(G_getPx(exchangeLb1),sy), "ac_hhzf_num_bkg.png", {anchorCcp=ccp(0,0.5), childNum=5})
		    -- local makeLb=G_addLb(lbBkg, G_getC(lbBkg), "", 22, {anchorCcp=ccp(0.5,0.5)})
		    local makeLb = GetTTFLabel("0", 22)
		    makeLb:setAnchorPoint(ccp(0.5, 0.5))
		    makeLb:setPosition(G_getC(lbBkg))
		    local inputStr
		    local function changeNum(num)
	        	makeLb:setString(num*cfg.exchangeRate)
				slider:setValue(num)
				exchangeLb2:setString("+"..(num*cfg.exchangeRate))
	        end
	        table.insert(self.tv_funTb, {shipId=shipKey, setNumFun=function(setNum)
	        	slider:setValue(setNum)
	        end, getNumFun=function()
	        	return tonumber(slider:getValue())
	    	end})
		    --点击输入框
			local function onEditBoxClick()
			end
			--输入框改变
			local function onEditBoxChange(fn, eB, str, type)
				if str and tonumber(str) then
			    	inputStr = math.ceil(tonumber(str)/cfg.exchangeRate)*cfg.exchangeRate --记录搜索内容
			    end
			end
			--输入框结束 输入完成后自动确认开始搜索
			local function onEditBoxEnd()
			    if inputStr and tonumber(inputStr) then
					local num = math.floor(tonumber(inputStr)/cfg.exchangeRate)
			    	changeNum(num)
			    end
			end
			local nameEditBox = customEditBox:new()
		    nameEditBox:init(lbBkg, makeLb, "inputNameBg.png", nil, -(self.layerNum - 1) * 20 - 2, 20, onEditBoxChange, nil, nil,nil, onEditBoxClick ,nil,nil,nil, onEditBoxEnd)
    
        	local function sliderTouch(handler,object)
        		-- if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
			        if slider then
			            local makeNum=math.floor(tonumber(slider:getValue()))
			            local oldNum = math.floor(tonumber(makeLb:getString())/cfg.exchangeRate)
					    if oldNum==makeNum then
					        do return end
					    end
					    changeNum(makeNum)
			        end
			    -- end
		    end
		    local spBg =CCSprite:createWithSpriteFrameName("newUI_proBkg.png");
		    local spPr =CCSprite:createWithSpriteFrameName("newUI_pro.png");
		    local spPr1 =CCSprite:createWithSpriteFrameName("newUI_pro3.png");
		    slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch);
		    slider:setTouchPriority(-(self.layerNum-1)*20-2);
		    slider:setIsSallow(true);
		    slider:setMinimumValue(0);
		    slider:setScale(0.9)

		    slider:setMaximumValue(maxNum)
		    slider:setPosition(ccp(250+moveX,sy))
		    slider:setTag(99)
		    cell:addChild(slider,2)
		  
		    local function touchAdd()
		    	-- if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
		        	slider:setValue(slider:getValue()+1);
		        -- end
		    end

		    local function touchMinus()
		    	-- if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
			        if slider:getValue()-1>0 then
			            slider:setValue(slider:getValue()-1);
			        end
			    -- end
		    end

		    local addSp=LuaCCSprite:createWithSpriteFrameName("newUI_plusBtn.png",touchAdd)
		    addSp:setPosition(ccp(G_SW-180+moveX-40,sy))
		    cell:addChild(addSp,5)
		    addSp:setTouchPriority(-(self.layerNum-1)*20-10);

		    local minusSp=LuaCCSprite:createWithSpriteFrameName("newUI_minBtn.png",touchMinus)
		    minusSp:setPosition(ccp(40+moveX+35,sy))
		    cell:addChild(minusSp,5)
		    minusSp:setTouchPriority(-(self.layerNum-1)*20-4);

		    

        end
       
        return cell
    elseif fn=="ccTouchBegan" then
        isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

function acHhzfSetTroopTab4:refresh()
	self.troopsTb = acHhzfVoApi:getTroops4Tb()
	if self.tv then
	    self.tv_funTb = {}
	    self.tv:reloadData()
	end
	self:refreshUI()
end

function acHhzfSetTroopTab4:dispose()
	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end

	self = nil
end
