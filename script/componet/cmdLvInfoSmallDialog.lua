cmdLvInfoSmallDialog=newSmallDialog:new()

function cmdLvInfoSmallDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogWidth = 530
    nc.dialogHeight = 590
    nc.layerNum = 4
    nc.parent = nil
    nc.closeCallBack = nil
    nc.titleStr = ""
    G_ap("boatImage/mainUi/cmdLvInfoSmallDialog/cmdLvInfoSmallDialog")

    return nc
end

function cmdLvInfoSmallDialog:initContent()

    self.expandIdx={}
    self.childrenTab={}
    self.normalHeight=155
    self.expandHeight=self.dialogHeight-140
    self.itemNum = 10
    self.titleHeight = 65
    self.itemHeight = 70

    local function nilFun()
        return
    end
    local function close()
        self:close()
    end
    local temp1 = G_addSp(self.bgLayer, ccp(G_getW(self.bgLayer)/2,G_getH(self.bgLayer)), "cmdLvInfo_titleBg.png", {anchorCcp=ccp(0.5,1),layerNum=self.layerNum,touchNum=9,callFun=close,scale=1.8})
    temp1:setOpacity(0)
    
    local temp = G_addSp(self.bgLayer, ccp(G_getW(self.bgLayer)/2,G_getH(self.bgLayer)-60), "cmdLvInfo_titleBg.png", {anchorCcp=ccp(0.5,1),noTouch=true})
    G_addLb(temp, ccp(100,G_getH(temp)/2), getlocal("RankScene_level"), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5),fColor=ccc3(228,144,122),noTouch=true})
    G_addLb(temp, ccp(400,G_getH(temp)/2), getlocal("unlockContent"), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5),fColor=ccc3(228,144,122),noTouch=true})


    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.dialogWidth,self.dialogHeight-110),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-8)
    self.tv:setPosition(ccp(0,20))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(60)
end

function cmdLvInfoSmallDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        local maxLv = tonumber(playerVoApi:getMaxLvByKey("buildingMaxLevel"))
        return math.ceil(maxLv/self.itemNum) 
     elseif fn=="tableCellSizeForIndex" then
        if self.expandIdx["k"..idx]~=nil then
            return CCSizeMake(self.bgLayer:getContentSize().width-10,self.titleHeight + self.itemNum * self.itemHeight)
        else
            return CCSizeMake(self.bgLayer:getContentSize().width-10,self.titleHeight)
        end
     elseif fn=="tableCellAtIndex" then
          local cell=CCTableViewCell:new()
          cell:autorelease()
          local maxLv = tonumber(playerVoApi:getMaxLvByKey("buildingMaxLevel"))
          if idx>=math.ceil(maxLv/self.itemNum) then
              return cell
          end
          self:loadCCTableViewCell(cell,idx)
          return cell
     elseif fn=="ccTouchBegan" then
         self.isMoved=false
         return true
     elseif fn=="ccTouchMoved" then
         self.isMoved=true
     elseif fn=="ccTouchEnded"  then
         
     end
end

function cmdLvInfoSmallDialog:loadCCTableViewCell(cell,idx,refresh)
    local expanded=false
    local num
    if self.expandIdx["k"..idx]==nil then
        expanded=false
        num = 0
    else
        expanded=true
        num = self.itemNum
    end
    
    local cellHeight = self.titleHeight + self.itemHeight * num
    cell:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-10, cellHeight))
    local rect = CCRect(0, 0, 50, 50);
    local capInSet = CCRect(20, 20, 10, 10);

    local function cellClick(hd,fn,idx)
        return self:cellClick(idx)
    end
    -- local headerSprie =LuaCCSprite:createWithSpriteFrameName("newUI_task_title_bg.png",cellClick)
    -- local headerSprie = LuaCCSprite:createWithSpriteFrameName("newRankSelfItemBg.png",cellClick)
    local headerSprie = LuaCCScale9Sprite:createWithSpriteFrameName("cmdLvInfo_textBg.png",CCRect(1, 1, 10, 10),cellClick)
    headerSprie:setContentSize(CCSizeMake(540, 55))
    headerSprie:ignoreAnchorPointForPosition(false)
    headerSprie:setAnchorPoint(ccp(0.5,0))
    headerSprie:setTag(1000+idx)
    headerSprie:setIsSallow(false)
    headerSprie:setTouchPriority(-(self.layerNum-1)*20-7)
    headerSprie:setPosition(ccp((self.bgLayer:getContentSize().width)/2,cellHeight-headerSprie:getContentSize().height))
    cell:addChild(headerSprie)

    if expanded==true then
        G_addSp(headerSprie, ccp(G_getW(headerSprie)-30,G_getH(headerSprie)/2), "cmdLvInfo_down.png", {noTouch=true,anchorCcp=ccp(0.5,0.5)})
    else
        G_addSp(headerSprie, ccp(G_getW(headerSprie)-30,G_getH(headerSprie)/2), "cmdLvInfo_right.png", {noTouch=true,anchorCcp=ccp(0.5,0.5)})
    end

    local startIndex = idx * self.itemNum

    local titleLb=GetTTFLabel(getlocal("commandershowTitle",{startIndex+1, startIndex+self.itemNum}),G_t5)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(100,G_getH(headerSprie)/2))
    titleLb:setColor(ccc3(224,223,172))
    headerSprie:addChild(titleLb)

    self.childrenTab["k"..idx] = {}
 
    if expanded then
        local posIndex = 0
        local posY
        local index,tspeed,tcapacity,unlock
        local cbCfg=buildingCfg[7]
        for i=num,1,-1 do

            index = startIndex + i
            
            tspeed=tonumber(Split(cbCfg.produceSpeed,",")[index])
            tcapacity=tonumber(Split(cbCfg.capacity,",")[index])
            -- 48级之前，每2级会开放1个普通资源点
            -- 60级之前，每10级开放1个石油点
            -- 3级开放：稀土工厂
            -- 5级开放：科研中心,军团
            -- 6级开放：第1个仓库
            -- 7级开放：装置车间
            -- 11级开放：第2个仓库
            -- 13级开放：第2个造船厂和改船厂

            unlock=""
            if index == 3 then
                unlock = getlocal("help3_t1_t6")
            elseif index == 5 then
                unlock = getlocal("sample_build_name_08")..","..getlocal("sample_build_name_15")
            elseif index == 6 then
                unlock = getlocal("commanderWarehouseUnlock",{1})
            elseif index == 7 then
                unlock = getlocal("propBuilding")
            elseif index == 11 then
                unlock = getlocal("commanderWarehouseUnlock",{2})
            elseif index == 13 then
                unlock = getlocal("commandershipBuildingUnlock",{2})..",\n"..getlocal("sample_build_name_14")
            end
            if index <= 48  and (index%2) == 0 then
                if unlock == "" then
                    unlock = getlocal("commanderResourceUnlock",{math.ceil(index/2) + 5})
                else
                    unlock = unlock..",\n"..getlocal("commanderResourceUnlock",{math.ceil(index/2)+5})
                end
            end

            if index <= 60 and (index%10) == 0 then
                if unlock == "" then
                unlock = getlocal("commanderOilUnlock",{math.ceil(index/10)})
                else
                unlock = unlock..",\n"..getlocal("commanderOilUnlock",{math.ceil(index/10)})
                end
            end

            if base.upperEnergyLimit == 1 then
                --当指挥中心等级分别在15/19/23/27级时,体力上限各增加5点,max为50点
                local cfg = {15,19,23,27}
                for i=1,SizeOfTable(cfg) do
                if index == cfg[i] then
                    if unlock == "" then
                    unlock = getlocal("energy_upperLimit",{5})
                    else
                    unlock = unlock..",\n"..getlocal("energy_upperLimit",{5})
                    end
                    break
                end
                end
            end
            

            if unlock == "" then
                unlock = "------"
            end

            posY = posIndex * self.itemHeight + self.itemHeight/2

            local lvLb=GetTTFLabel(index,G_t5)
            lvLb:setAnchorPoint(ccp(0.5,0.5))
            lvLb:setPosition(ccp(100,posY))
            cell:addChild(lvLb) 
            -- lvLb:setColor(G_ColorGreen)
            table.insert(self.childrenTab["k"..idx],lvLb)


            -- local produceLb=GetTTFLabel(tspeed,G_t6)
            -- produceLb:setAnchorPoint(ccp(0.5,0.5))
            -- produceLb:setPosition(ccp(150,posY))
            -- cell:addChild(produceLb) 
            -- table.insert(self.childrenTab["k"..idx],produceLb)



            -- local capacityLb=GetTTFLabel(tcapacity,G_t6)
            -- capacityLb:setAnchorPoint(ccp(0.5,0.5))
            -- capacityLb:setPosition(ccp(295,posY))
            -- cell:addChild(capacityLb) 
            -- table.insert(self.childrenTab["k"..idx],capacityLb)


            local unlockLb=GetTTFLabelWrap(unlock,G_t6,CCSizeMake(250,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            unlockLb:setAnchorPoint(ccp(0.5,0.5))
            unlockLb:setPosition(ccp(400,posY))
            cell:addChild(unlockLb) 
            table.insert(self.childrenTab["k"..idx],unlockLb)

            local lineSp=CCSprite:createWithSpriteFrameName("cmdLvInfo_split.png")
            lineSp:setScale(600/lineSp:getContentSize().width)
            lineSp:setPosition(ccp(320,posIndex * self.itemHeight))
            cell:addChild(lineSp)
            table.insert(self.childrenTab["k"..idx],lineSp)

            posIndex = posIndex + 1
        end

    end
end

--点击了cell或cell上某个按钮
function cmdLvInfoSmallDialog:cellClick(idx)
    if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
        PlayEffect(audioCfg.mouseClick)
        if self.expandIdx["k"..(idx-1000)]==nil then
                self.expandIdx["k"..(idx-1000)]=idx-1000
                self.tv:openByCellIndex(idx-1000,self.titleHeight)
        else
            self.expandIdx["k"..(idx-1000)]=nil
            if self.childrenTab and self.childrenTab["k"..(idx-1000)] then
              local childrens = self.childrenTab["k"..(idx-1000)]
              for k,v in pairs(childrens) do
                  if v then
                      v:runAction(CCFadeOut:create(0.3))
                  end
              end
            end
            self.tv:closeByCellIndex(idx-1000,self.titleHeight + self.itemHeight * self.itemNum)
        end
    end
end

function cmdLvInfoSmallDialog:dispose()

    if self.bgLayer and tolua.cast(self.bgLayer, "LuaCCScale9Sprite") then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    G_rp("boatImage/mainUi/cmdLvInfoSmallDialog/cmdLvInfoSmallDialog")

end