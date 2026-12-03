alienWeaponMainTab3={}

function alienWeaponMainTab3:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer = nil
    self.parent = nil
    self.layerNum = nil

    self.tv = nil
    
    self.weaponShowTb = nil

    self.weaponShowNum = nil -- 拥有的武器的个数

    self.tvWeaponNum = nil--tv中武器显示的行数

    return nc
end

function alienWeaponMainTab3:init(layerNum,parent)
    self.bgLayer=CCLayer:create()--CCLayerColor:create(ccc4(255,0,0,100))--
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()

    return self.bgLayer
end

function alienWeaponMainTab3:initTableView()
    self.weaponShowTb = alienWeaponVoApi:getWeaponBookListForShow()
    self.weaponShowNum = SizeOfTable(self.weaponShowTb)
    self.tvWeaponNum =  math.ceil(self.weaponShowNum/3)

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

function alienWeaponMainTab3:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvWeaponNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.bgLayer:getContentSize().width-60,240)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local cellWidth = self.bgLayer:getContentSize().width-60
        local cellHeight

        
        local function delayshow()
          if self and self.bgLayer then
            if idx < self.tvWeaponNum then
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
                          -- 显示武器信息
                          smallDialog:showAlienWeaponInfoDialog(CCSizeMake(600,700),true,self.layerNum+1,{id=tag,lv=0,sLv=0},nil,true)
                      end
                end
                local showIndexStart = idx * 3--每一行的第一个显示的ID 是3的倍数{0，1，2}，{3，4，5}，{6，7，8}
                
                local showItemCfgId
                local showIndex
                local bgWidth = cellWidth/3--（总显示宽度 - 左右两边预留的宽度）/显示总个数=每个框占的宽度
                local bgStartX
                for i=1,3 do --1行显示3个
                    showIndex = showIndexStart + i
                    if showIndex > self.weaponShowNum then
                        do return end
                    end
                    showItemCfgId = self.weaponShowTb[showIndex]
                    bgStartX = bgWidth/2 + (i - 1) * bgWidth
                    local weaponIcon = alienWeaponVoApi:getWeaponIcon(showItemCfgId,showDetailDialog,true,nil,nil)
                    if weaponIcon then
                        weaponIcon:setTouchPriority(((-(self.layerNum-1)*20-2)))
                        weaponIcon:setAnchorPoint(ccp(0.5,1))
                        weaponIcon:setPosition(ccp(bgStartX,cellHeight))
                        cell:addChild(weaponIcon)
                    end
                end
            end
          end
        end
        if idx<=4 then
          delayshow()
        else
          local dly=CCDelayTime:create((idx+1)*0.1)
          local callFunc=CCCallFunc:create(delayshow)
          local seq=CCSequence:createWithTwoActions(dly,callFunc)
          cell:runAction(seq)
        end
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

function alienWeaponMainTab3:refresh()
    if self then
        if self.tv then
            self.tv:reloadData()
        end
    end
end

function alienWeaponMainTab3:closeParent()
    if self.parent then
        self.parent:close()
    end
end

function alienWeaponMainTab3:dispose()
    self.bgLayer = nil
    self.parent = nil
    self.layerNum = nil

    self.tv = nil
    
    self.weaponShowTb = nil
    self.weaponShowNum = nil -- 拥有的武器的个数

    self.tvWeaponNum = nil--tv中武器显示的行数
end


