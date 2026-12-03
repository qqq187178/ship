alienWeaponMainTab1={}

function alienWeaponMainTab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer = nil
    self.parent = nil
    self.layerNum = nil

    self.tv = nil
    
    self.weaponShowTb = nil
    self.fragmentShowTb = nil

    self.weaponShowNum = nil -- 拥有的武器的个数
    self.fragmentShowNum = nil --拥有的武器的个数

    self.tvWeaponNum = nil--tv中武器显示的行数
    self.tvFragmentNum = nil--tv中武器碎片显示的行数

    return nc
end

function alienWeaponMainTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()--CCLayerColor:create(ccc4(255,0,0,100))--
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()

    return self.bgLayer
end

function alienWeaponMainTab1:initTableView()
    self.weaponShowTb = alienWeaponVoApi:getWeaponListForShow()
    self.fragmentShowTb = alienWeaponVoApi:getWeaponFragmentListForShow(false)
    self.weaponShowNum = SizeOfTable(self.weaponShowTb)
    self.fragmentShowNum = SizeOfTable(self.fragmentShowTb)

    self.tvWeaponNum = 1--tv中武器显示的行数
    if self.weaponShowNum > 0 then
        self.tvWeaponNum =  math.ceil(self.weaponShowNum/3)
    end
    
    self.tvFragmentNum = 0--tv中武器碎片显示的行数
    if self.fragmentShowNum > 0 then
        self.tvFragmentNum = math.ceil(self.fragmentShowNum/3) + 1-- 预留一行显示标题
    end

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-60,self.bgLayer:getContentSize().height-200),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(30,30))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)
end

function alienWeaponMainTab1:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvWeaponNum + self.tvFragmentNum
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize=CCSizeMake(self.bgLayer:getContentSize().width-60,240)
        if self.weaponShowNum == 0 and idx == 0 then--当前没有获得任何武器的提示文字
            if self.fragmentShowNum == 0 then
                tmpSize=CCSizeMake(self.bgLayer:getContentSize().width-60,self.bgLayer:getContentSize().height-200)
            else 
                tmpSize=CCSizeMake(self.bgLayer:getContentSize().width-60,60)
            end
        elseif self.fragmentShowNum > 0 and idx == self.tvWeaponNum then--碎片标题
            tmpSize=CCSizeMake(self.bgLayer:getContentSize().width-60,60)
        end
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local cellWidth = self.bgLayer:getContentSize().width-60
        local cellHeight

        
        local function delayshow()
          if self and self.bgLayer then
            if idx == 0 and self.weaponShowNum == 0 then--当前没有获得任何武器的提示文字
                local noFontSize = 1
                if self.fragmentShowNum == 0 then
                    cellHeight = self.bgLayer:getContentSize().height-200
                    noFontSize = 34
                else 
                    cellHeight = 60
                    noFontSize = 28
                end
                local noHadWeaponLb = GetTTFLabel(getlocal("alienWeapon_noHadWeapon"),G_t5)
                noHadWeaponLb:setAnchorPoint(ccp(0.5,0.5))
                noHadWeaponLb:setPosition(ccp(cellWidth/2,cellHeight/2))
                cell:addChild(noHadWeaponLb)
                -- noHadWeaponLb:setColor(G_ColorRed)
                
            elseif idx < self.tvWeaponNum then
                cellHeight = 240
                --显示武器列表
                local function showDetailDialog(tag)
                      if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                          if G_checkClickEnable()==false then
                              do
                                  return
                              end
                          else
                              base.setWaitTime=G_getCurDeviceMillTime()
                          end
                          alienWeaponVoApi:showAlienWeaponDetailDialog(self.layerNum+1,tag,self)
                      end
                end
                local showIndexStart = idx * 3--每一行的第一个显示的ID 是3的倍数{0，1，2}，{3，4，5}，{6，7，8}
                
                local showItem
                local showIndex
                local bgWidth = cellWidth/3--（总显示宽度 - 左右两边预留的宽度）/显示总个数=每个框占的宽度
                local bgStartX
                for i=1,3 do --1行显示3个
                    showIndex = showIndexStart + i
                    if showIndex > self.weaponShowNum then
                        do return end
                    end
                    showItem = self.weaponShowTb[showIndex]
                    bgStartX = bgWidth/2 + (i - 1) * bgWidth
                    local weaponIcon = alienWeaponVoApi:getWeaponIcon(showItem.id,showDetailDialog,nil,nil,true)
                    if weaponIcon then
                        weaponIcon:setTouchPriority(((-(self.layerNum-1)*20-2)))
                        weaponIcon:setAnchorPoint(ccp(0.5,1))
                        weaponIcon:setPosition(ccp(bgStartX,cellHeight))
                        cell:addChild(weaponIcon)
                    end
                end
            elseif idx == self.tvWeaponNum and self.fragmentShowNum > 0 then--碎片标题
                cellHeight = 60
                local titleBg=LuaCCScale9Sprite:createWithSpriteFrameName("allianceHeaderBg.png",CCRect(20, 20, 10, 10),function ()end)
                titleBg:setContentSize(CCSizeMake(cellWidth,cellHeight - 9))
                titleBg:setAnchorPoint(ccp(0.5,0))
                titleBg:setPosition(ccp(cellWidth/2,9))
                cell:addChild(titleBg)

                local hadfragmentTitleLb = GetTTFLabel(getlocal("alienWeapon_list_fTip"),G_t4)
                hadfragmentTitleLb:setAnchorPoint(ccp(0.5,0.5))
                hadfragmentTitleLb:setPosition(getCenterPoint(titleBg))
                titleBg:addChild(hadfragmentTitleLb)
                -- hadfragmentTitleLb:setColor(G_ColorBlue)
            elseif idx > self.tvWeaponNum then
                --显示武器碎片列表
                cellHeight = 240
                local function gotoCompose(tag)
                    if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                        if G_checkClickEnable()==false then
                            do
                                return
                            end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        local fCfg = alienWeaponVoApi:getWeaponFragmentCfgById(tag)
                        if fCfg then
                            local currentNum = alienWeaponVoApi:getWeaponFragmentNumById(tag)
                            if currentNum >= fCfg.cost then
                                local function sureCompose()
                                    self:sureGotoCompose(tag)
                                end
                                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureCompose,getlocal("dialog_title_prompt"),getlocal("alienWeapon_list_composeSure",{fCfg.cost,alienWeaponVoApi:getWeaponName(fCfg.weaponId)}),nil,self.layerNum+1)
                            else
                                -- 显示武器信息
                                local weaponVo = {id=fCfg.weaponId,lv=0,sLv=0}
                                smallDialog:showAlienWeaponInfoDialog(CCSizeMake(600,700),true,self.layerNum+1,weaponVo)
                            end
                        end
                    end
                end
                local showIndexStart = (idx - self.tvWeaponNum - 1) * 3 --每一行的第一个显示的ID 是3的倍数{0，1，2}，{3，4，5}，{6，7，8}

                local showItem
                local showIndex
                local bgWidth = cellWidth/3--（总显示宽度 - 左右两边预留的宽度）/显示总个数=每个框占的宽度
                local bgStartX
                for i=1,3 do --1行显示3个
                    showIndex = showIndexStart + i
                    if showIndex > self.fragmentShowNum then
                      do return end
                    end
                    showItem = self.fragmentShowTb[showIndex]
                    bgStartX = bgWidth/2 + (i - 1) * bgWidth
                    local fIcon = alienWeaponVoApi:getWeaponFragmentIcon(showItem.id,gotoCompose,true)
                    if fIcon then
                        fIcon:setTouchPriority(((-(self.layerNum-1)*20-2)))
                        fIcon:setAnchorPoint(ccp(0.5,1))
                        fIcon:setPosition(ccp(bgStartX,cellHeight))
                        cell:addChild(fIcon)
                    end
                end
            end
          end
        end
        -- if idx<=4 then
          delayshow()
        -- else
        --   local dly=CCDelayTime:create((idx+1)*0.1)
        --   local callFunc=CCCallFunc:create(delayshow)
        --   local seq=CCSequence:createWithTwoActions(dly,callFunc)
        --   cell:runAction(seq)
        -- end

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
        
    elseif fn=="ccScrollEnable" then
        if newGuidMgr:isNewGuiding()==true then
             return 0
        else
             return 1
        end
    end
end

function alienWeaponMainTab1:sureGotoCompose(fID)
    alienWeaponVoApi:fragmentCompose(fID,nil,self.layerNum + 1)
end

function alienWeaponMainTab1:refresh()
    if self then
        self.weaponShowTb = alienWeaponVoApi:getWeaponListForShow()
        self.fragmentShowTb = alienWeaponVoApi:getWeaponFragmentListForShow(false)
        self.weaponShowNum = SizeOfTable(self.weaponShowTb)
        self.fragmentShowNum = SizeOfTable(self.fragmentShowTb)

        self.tvWeaponNum = 1--tv中武器显示的行数
        if self.weaponShowNum > 0 then
            self.tvWeaponNum =  math.ceil(self.weaponShowNum/3)
        end
        
        self.tvFragmentNum = 0--tv中武器碎片显示的行数
        if self.fragmentShowNum > 0 then
            self.tvFragmentNum = math.ceil(self.fragmentShowNum/3) + 1-- 预留一行显示标题
        end
        if self.tv then
            self.tv:reloadData()
        end
    end
end

function alienWeaponMainTab1:closeParent()
    if self.parent then
        self.parent:close()
    end
end

function alienWeaponMainTab1:dispose()
    self.bgLayer = nil
    self.parent = nil
    self.layerNum = nil

    self.tv = nil
    
    self.weaponShowTb = nil
    self.fragmentShowTb = nil
    self.weaponShowNum = nil -- 拥有的武器的个数
    self.fragmentShowNum = nil --拥有的武器的个数

    self.tvWeaponNum = nil--tv中武器显示的行数
    self.tvFragmentNum = nil--tv中武器碎片显示的行数
end


