acWnxpJJTab2_1={}

function acWnxpJJTab2_1:new()
    local nc = {}
    setmetatable(nc, self)
	self.__index=self
	return nc
end	

function acWnxpJJTab2_1:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    self:initTableView()
    return self.bgLayer
end

function acWnxpJJTab2_1:initTableView()
    self.vo = acWnxpVoApi:getAcVo()
    self.taskLayer=CCLayer:create()
    self.taskLayer:setContentSize(CCSizeMake(G_SW,G_SH))
    self.taskLayer:setPosition(0,0)
    self.bgLayer:addChild(self.taskLayer)

    self.taskData = acWnxpVoApi:getSortData("task")
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW,G_SH- 208),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-2)
    self.tv:setPosition(ccp(0,0))
    self.taskLayer:addChild(self.tv)

    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
    local rect=CCSizeMake(G_SW,60)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(200)
    touchDialogBg:setAnchorPoint(ccp(0,0))
    touchDialogBg:setPosition(ccp(0,0))
    self.bgLayer:addChild(touchDialogBg,5)
    local str = getlocal("ac_wnxp_resetTip")
    local tips = G_addWrapLb(touchDialogBg,ccp(G_SW / 2,30),str,G_getLS(20,16),G_SW,{anchorCcp=ccp(0.5, 0.5),lbType="center",fColor = ccc3(244,135,57)})
end

function acWnxpJJTab2_1:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        if(next(self.taskData)==nil)then
            return 0
        end
        return #self.taskData
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(G_SW,105)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local function cellClick()
            -- body
        end
        local cellNode
        local bW,bH= 620,100
        local cellIndex = idx + 1
        local cellData = self.taskData[cellIndex]
        if cellData then
            local bkg =LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png",CCRect(14, 14, 1, 1),cellClick)
            bkg:setContentSize(CCSizeMake(bW,bH))
            bkg:setAnchorPoint(ccp(0.5,0.5))
            bkg:setPosition(ccp(G_SW / 2,105 /2))
            cell:addChild(bkg)
            
            local text_floor =G_addSp(bkg, ccp(2,bH), "newUI_bkg8.png", {anchorCcp=ccp(0,1)})
    
            local taksName = G_addWrapLb(text_floor,ccp(0,G_getH(text_floor) / 2),"",G_getLS(20,16),G_SW - 5,{lbType = "left"})

            local taksDes = G_addWrapLb(bkg,ccp(15,bH / 2 - 20),"",G_getLS(20,16),G_SW - 5,{lbType = "left"})
          
            local function goBtnCallback1(idx,y)
                self:goBtnBack(idx)
            end
            local goBtn,goBtnMu,goBtnLb = G_addBtn(bkg,self.layerNum,ccp(G_SW - 40,bH / 2),"","newUI_btn5.png","newUI_btn5.png",goBtnCallback1,{anchorCcp = ccp(1,0.5),tag = cellIndex})
            goBtn:setSelectedImage(nil)
          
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

function acWnxpJJTab2_1:updateCell(cell,idx)
    local cellCfg = self.taskData[idx]
    local cellData = self.vo.taskTb[cellCfg.index]
    local curV = cellData[1]
    if curV > cellCfg.num then
        curV = cellCfg.num
    end
    cell.taksName:setString(getlocal("ac_wnxp_task_" ..cellCfg.type,{FormatNumber(cellCfg.num)}))
    cell.taksDes:setString(getlocal("ac_wnxp_v9_progress",{FormatNumber(cellCfg.scoreGet)}))
    local state = acWnxpVoApi:getTaskState(cellCfg.index)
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

function acWnxpJJTab2_1:goBtnBack(idx)
    local cellCfg = self.taskData[idx]
    local state = acWnxpVoApi:getTaskState(cellCfg.index)
    if state == 3 then
        return 
    end
    if state == 1 then  
        if cellCfg.type == "lc" then
            G_goToDialog("gl",3,true)
        else
            G_goToDialog(cellCfg.type,3,true)
        end
    elseif state == 2 then 
        local function taskRewardCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.wnxp then
                acWnxpVoApi:updateData(sData.data.wnxp)
                if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                    FormatItem2(sData.data.wnxp.reward, true, true)
                    local cellCfg = self.taskData[idx]
                    acWnxpVoApi:daDian("t_"..cellCfg.index,1)
                    self.taskData = acWnxpVoApi:getSortData("task")
                    self.tv:reloadData()
                    if sData.data.wnxp.sget and sData.data.wnxp.sget > 0 then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_wnxp_task_getSuccessTip_v2",{sData.data.wnxp.sget}),28)
                    end
                end
            end
        end
        socketHelper:wnxp_getReward(1,cellCfg.index,nil,nil,taskRewardCallBack)
    end
end

function acWnxpJJTab2_1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
