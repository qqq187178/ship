acWnxpJJTab2_2={}

function acWnxpJJTab2_2:new()
    local nc = {}
    setmetatable(nc, self)
	self.__index=self
	return nc
end	

function acWnxpJJTab2_2:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    self:initTableView()
    return self.bgLayer
end

function acWnxpJJTab2_2:initTableView()
    self.vo = acWnxpVoApi:getAcVo()
    self.taskLayer=CCLayer:create()
    self.taskLayer:setContentSize(CCSizeMake(G_SW,G_SH))
    self.taskLayer:setPosition(0,0)
    self.bgLayer:addChild(self.taskLayer)

    self.vo = acWnxpVoApi:getAcVo()
    local banner = G_addSp(self.bgLayer,ccp(0,G_SH - 306),"ac_hzky_jj_banner.png",{anchorCcp = ccp(0,0)})
    self.gemValue = G_addWrapLb(banner,ccp(35,G_getH(banner) - 35),"",G_getLS(18,16),G_SW - 40,{lbType = "left"})
    local tips = G_addWrapLb(banner,ccp(35,G_getPy(self.gemValue) - 50),getlocal("ac_wnxp_recharge_desc"),G_getLS(18,16),G_SW - 40,{lbType = "left"})
    
    self.taskData = acWnxpVoApi:getSortData("recharge")
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW,G_SH- 308),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,0))
    self.taskLayer:addChild(self.tv)
end

function acWnxpJJTab2_2:updateUI()
    self.gemValue:setString(getlocal("ac_wnxp_rechargeValue",{self.vo.gems}))
end

function acWnxpJJTab2_2:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        if(next(self.taskData)==nil)then
            return 0
        end
        return #self.taskData
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(G_SW,150)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local function cellClick()
            -- body
        end
        local cellNode
        local bW,bH= 620,145
        local cellIndex = idx + 1
        local cellData = self.taskData[cellIndex]
        if cellData then
            local bkg =LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png",CCRect(14, 14, 1, 1),cellClick)
            bkg:setContentSize(CCSizeMake(bW,bH))
            bkg:setAnchorPoint(ccp(0.5,0.5))
            bkg:setPosition(ccp(G_SW / 2,150 /2))
            cell:addChild(bkg)
            
            local text_floor =G_addSp(bkg, ccp(2,bH), "newUI_bkg8.png", {anchorCcp=ccp(0,1)})
    
            local taksName = G_addWrapLb(text_floor,ccp(0,G_getH(text_floor) / 2),"",G_getLS(20,16),G_SW - 5,{lbType = "left"})

            local taksDes = G_addWrapLb(bkg,ccp(bW - 35,bH - 30),"",G_getLS(20,16),G_SW - 5,{anchorCcp = ccp(1,0.5),lbType = "right"})
          
            local function goBtnCallback1(idx,y)
                self:goBtnBack(idx)
            end
            local goBtn,goBtnMu,goBtnLb = G_addBtn(bkg,self.layerNum,ccp(G_SW - 40,bH / 2 - 10),"","newUI_btn5.png","newUI_btn5.png",goBtnCallback1,{anchorCcp = ccp(1,0.5),tag = cellIndex})
            goBtn:setSelectedImage(nil)

            local rd = FormatItem(cellData.r, nil, true)
            local sx = 50
            local midW1 = 10
            local itemW1 = 80
            for k,v in pairs(rd) do
                local icon,iconScale
                icon,iconScale = G_getItemIcon(v,itemW1,true,self.layerNum)
                icon:setTouchPriority(-(self.layerNum-1)*20-2)
                icon:setAnchorPoint(ccp(0.5,0.5))
                icon:setPosition((k-1) * (itemW1 + midW1) + sx,53)
                bkg:addChild(icon)
                local numLb=GetTTFLabel("x"..FormatNumber(v.num),18 / iconScale)
                numLb:setAnchorPoint(ccp(1,0))
                numLb:setTag(88)
                numLb:setPosition(icon:getContentSize().width-5,2)
                icon:addChild(numLb)
        
                if v.type == "p" then
                    G_showPropDetail2(v.key,icon,nil,nil,self.layerNum,88,0)
                end
            end
            cellNode = {goBtn = goBtn,taksName = taksName,btnLable = goBtnLb,taksDes = taksDes}
        end
        self:updateCell(cellNode,idx + 1)
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then

    elseif fn=="ccTouchEnded"  then
       
    end
end

function acWnxpJJTab2_2:updateCell(cell,idx)
    local cellCfg = self.taskData[idx]
    local cellData = self.vo.rechargeTb[cellCfg.index]
    -- local curV = cellData[1]
    -- if curV > cellCfg.rechargeNum then
    --     curV = cellCfg.rechargeNum
    -- end
    cell.taksName:setString(getlocal("ac_wnxp_rechargeTask",{FormatNumber(cellCfg.rechargeNum)}))
    cell.taksDes:setString(getlocal("ac_wnxp_v9_progress",{FormatNumber(cellCfg.scoreGet)}))
    local state = acWnxpVoApi:getRechargeState(cellCfg.index)
    if state == 1 then  
        cell.goBtn:setEnabled(true)
        local spNormal = CCSprite:createWithSpriteFrameName("newUI_btn5.png")
        cell.goBtn:setNormalImage(spNormal)
        cell.btnLable:setString(getlocal("ac_zjzb_lb8"))
    elseif state == 2 then 
        cell.goBtn:setEnabled(true)
        local spNormal = CCSprite:createWithSpriteFrameName("newUI_btn6.png")
        cell.btnLable:setString(getlocal("superEquipLimit_tab1_drawBtn"))
        cell.goBtn:setNormalImage(spNormal)
    elseif state == 3 then 
        local spNormal = CCSprite:createWithSpriteFrameName("newUI_btn5.png")
        cell.goBtn:setNormalImage(spNormal)
        cell.goBtn:setEnabled(false)
        cell.btnLable:setString(getlocal("activity_jinjiezhuangbei_2"))
    end
end 

function acWnxpJJTab2_2:goBtnBack(idx)
    local cellCfg = self.taskData[idx]
    local state = acWnxpVoApi:getRechargeState(cellCfg.index)
    if state == 3 then
        return 
    end
    if state == 1 then  
        G_goToDialog("gl",3,true)
    elseif state == 2 then 
        local function taskRewardCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.wnxp then
                acWnxpVoApi:updateData(sData.data.wnxp)
                if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                    self.taskData = acWnxpVoApi:getSortData("recharge")
                    self.tv:reloadData()
                    FormatItem2(sData.data.wnxp.reward, true, true)
                    local cellCfg = self.taskData[idx]
                    if sData.data.wnxp.sget and sData.data.wnxp.sget > 0 then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_wnxp_task_getSuccessTip_v2",{sData.data.wnxp.sget}),28)
                    end
                end
            end
        end
        socketHelper:wnxp_getReward(3,cellCfg.index,nil,nil,taskRewardCallBack)
    end
end

function acWnxpJJTab2_2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
