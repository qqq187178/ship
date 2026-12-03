vipTabNew={}


function vipTabNew:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.bgLayer=nil
    self.layerNum=nil
    self.lastSelected = nil --上一次选择显示的vip
    self.isTodayFlag = true
    self.vipLevel=nil --vip等级
    return nc
end

function vipTabNew:init(layerNum)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self:initLayer()
    -- self:initBottom()
    return self.bgLayer
end

function vipTabNew:initLayer(tag)
    self.list={}
    self.dlist={}
    local num=playerVoApi:getMaxLvByKey("maxVip")+1
    self.num=num
    self.lastSelected = playerVoApi:getVipLevel()
    for i=1,num do
        require "luascript/script/game/scene/gamedialog/vipDialog/vipDetailDialogNew"
        local atDialog=vipDetailDialog:new(self)
        local layer=atDialog:init(self.layerNum,i)
        self.bgLayer:addChild(layer,1)

        layer:setPosition(ccp(0,0))

        self.list[i]=layer
        self.dlist[i]=atDialog
    end

    local function moveHalder()
        local i=self.page
        if self.dlist and self.dlist[i] and self.dlist[i].tv then
            if self.dlist[i].tv:getScrollEnable()==false and self.dlist[i].tv:getIsScrolled()==false then
                return true
            else
                return false
            end
        end
    end

    require "luascript/script/componet/pageDialog"
    self.taskLayer=pageDialog:new()
    local page
    if tag then
      page= tag
    else
      page=playerVoApi:getVipLevel()+1
    end

    if page>num then
        self.page=1
    else
        self.page=page
    end
    
    local isShowBg=false
    local isShowPageBtn=true
    local function onPage(topage)
        self.curTankTab=self.dlist[topage]
        self.page=topage
    end
    local posY=G_VisibleSizeHeight/2
    local leftBtnPos=ccp(15,posY)
    local rightBtnPos=ccp(self.bgLayer:getContentSize().width -30,posY)
    local btnSrc = "leftBtn_vip.png"
    local specialTb = {}
    specialTb[1] =true
    specialTb[2] =4
    specialTb[3] ={}
    specialTb[3][1] ="vipDaily"
    specialTb[3][2] =self.num
    specialTb[3][3] =true
    local pageLayer=self.taskLayer:create("panelItemBg.png",CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight),CCRect(20, 20, 10, 10),self.bgLayer,ccp(0,0),self.layerNum,self.page,self.list,isShowBg,isShowPageBtn,onPage,leftBtnPos,rightBtnPos,moveHalder,nil,nil,btnSrc,nil,specialTb)
    self.curTankTab=self.dlist[1]

    self.initFlag = true
end

function vipTabNew:hidePageLayer()
    if self and self.taskLayer then
        if self.taskLayer.hide then
            self.taskLayer:hide()
        end
    end
end
function vipTabNew:showPageLayer()
    if self and self.taskLayer then
        if self.taskLayer.show then
            self.taskLayer:show()
        end
    end
end


function vipTabNew:tick()
    --跨天刷新
    local vipDailyReceiveTb = vipVoApi:getVipDailyReceiveTb()
    if self.isTodayFlag == true and G_isToday(vipDailyReceiveTb.t) == false then
        self.isTodayFlag = false
        for i=1,(playerVoApi:getMaxLvByKey("maxVip")+1) do
          local panel = self.dlist[i]
          if panel then
              panel:refresh(1)
          end
        end
    end

    if self.initFlag == true then
        --vip升级刷新
        local currentVip = playerVoApi:getVipLevel()
        if self.vipLevel~= currentVip then
            self.curTankTab=self.dlist[currentVip+1]
            self.page=currentVip+1
            if self.vipLevel ~= nil then
                local panel = self.dlist[currentVip+1]
                if panel then
                    panel:refresh(2,self.vipLevel)
                end
            end
            if self and self.taskLayer then
                self.taskLayer:refresh(currentVip+1)
            end
        end
        self.vipLevel = playerVoApi:getVipLevel()
    end

end

function vipTabNew:dispose()
    if self.dlist then
        for k,v in pairs(self.dlist) do
            if v and v.dispose then
                v:dispose()
            end
        end
    end
    if self and self.taskLayer and self.taskLayer.dispose then
        self.taskLayer:dispose()
    end
    self.list=nil
    self.dlist=nil
    self.taskLayer=nil
    self.curTankTab=nil
    self.bgLayer=nil
    self.bgLayer=nil
    self.layerNum=nil
    self.isTodayFlag = nil
end