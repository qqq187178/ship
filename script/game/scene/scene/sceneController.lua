sceneController={
    curIndex=1
}

function sceneController:changeSceneByIndex(index)
    self.curIndex=index
    if index==0 then
       mainLandScene:setHide()
       portScene:setShow()
       worldScene:setHide()
    elseif index==2 then
       mainLandScene:setHide()
       portScene:setHide()
       worldScene:setShow()
    end
end

function sceneController:getNextIndex()
    if self.curIndex>=3 then
        return 1
    else
        return self.curIndex+1
    end
end