acLzjsTab2={}

function acLzjsTab2:new()
    local nc = {}
    setmetatable(nc, self)
	self.__index=self
	return nc
end	

function acLzjsTab2:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    self:initTableView()
    return self.bgLayer
end

function acLzjsTab2:initTableView()
    self.vo = acLzjsVoApi:getAcVo()
    self.taskLayer=CCLayer:create()
    self.taskLayer:setContentSize(CCSizeMake(G_SW,G_SH))
    self.taskLayer:setPosition(0,0)
    self.bgLayer:addChild(self.taskLayer)

    self.taskData = acLzjsVoApi:getSortData()
    
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW,G_SH- 145),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,0))
    self.taskLayer:addChild(self.tv)

    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
    local rect=CCSizeMake(G_SW,60)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(200)
    touchDialogBg:setAnchorPoint(ccp(0,0))
    touchDialogBg:setPosition(ccp(0,0))
    self.bgLayer:addChild(touchDialogBg,5)
    local str = getlocal("ac_lzjs_resetTip")
    local tips = G_addWrapLb(touchDialogBg,ccp(G_SW / 2,30),str,G_getLS(20,16),G_SW,{anchorCcp=ccp(0.5, 0.5),lbType="center",fColor = ccc3(244,135,57)})
end

function acLzjsTab2:updateUI()

end

function acLzjsTab2:eventHandler(handler,fn,idx,cel)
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

            -- local taksDes = G_addWrapLb(bkg,ccp(bW - 35,bH - 30),"",G_getLS(20,16),G_SW - 5,{anchorCcp = ccp(1,0.5),lbType = "right"})
          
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
            cellNode = {goBtn = goBtn,taksName = taksName,btnLable = goBtnLb}
        end
        self:updateCell(cellNode,idx + 1)
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then

    elseif fn=="ccTouchEnded"  then
       
    end
end

function acLzjsTab2:updateCell(cell,idx)
    local cellCfg = self.taskData[idx]
    local cellData = self.vo.task[cellCfg.index]
    local params = {}
    if cellCfg.index > 1 then
        local cur = cellData[1] > cellCfg.value and cellCfg.value or cellData[1]
        params = {[1] = FormatNumber(cur),[2] = FormatNumber(cellCfg.value)}
    end
    local title = G_getTaskName(cellCfg.type,params)
    cell.taksName:setString(title)
    local state = acLzjsVoApi:getTaskState(cellCfg.index)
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

function acLzjsTab2:goBtnBack(idx)
    local cellCfg = self.taskData[idx]
    local state = acLzjsVoApi:getTaskState(cellCfg.index)
    if state == 3 then
        return 
    end
    if state == 1 then  
        G_goToDialog(cellCfg.type, self.layerNum,true)
    elseif state == 2 then 
        local function taskRewardCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.lzjs then
                acLzjsVoApi:updateData(sData.data.lzjs)
                G_dadian2("ac_lzjs_task_"..cellCfg.index,1)
                if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                    self.taskData = acLzjsVoApi:getSortData()
                    self.tv:reloadData()
                    FormatItem2(sData.data.reward, true, true)
                    self.parent["acTab1"]:refreshItemContent(self)  --刷新第一个页签的道具数量
                end
            end
        end
        socketHelper:lzjs_task(cellCfg.index,taskRewardCallBack)
    end
end

function acLzjsTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
